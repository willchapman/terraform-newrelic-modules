#!/usr/bin/env python3
"""Write Terraform and import blocks for alerting that already exists in New Relic.

Read-only: it queries New Relic and writes files, and never changes the account.
Needs NEW_RELIC_API_KEY (user key) and NEW_RELIC_ACCOUNT_ID.
"""
import argparse, fnmatch, json, os, pathlib, re, sys, urllib.request

HOSTS = {"US": "api.newrelic.com", "EU": "api.eu.newrelic.com", "JP": "api.jp.newrelic.com", "GOV": "gov-api.newrelic.com"}
CONDITION_DEFAULTS = {
    "type": "static", "enabled": True, "violation_time_limit_seconds": 259200, "aggregation_window": 60,
    "aggregation_method": "event_flow", "aggregation_delay": 120, "aggregation_timer": 60, "fill_option": "none",
    "open_violation_on_expiration": False, "close_violations_on_expiration": False, "ignore_on_expected_termination": False,
}
TERM_DEFAULTS = {"operator": "above", "duration": 300, "occurrences": "all"}
POLICIES = "query($a:Int!,$n:String){actor{account(id:$a){alerts{policiesSearch(cursor:$n){nextCursor policies{id name incidentPreference}}}}}}"
CONDITIONS = """query($a:Int!,$n:String){actor{account(id:$a){alerts{nrqlConditionsSearch(cursor:$n){nextCursor nrqlConditions{
  id policyId name type enabled description runbookUrl titleTemplate violationTimeLimitSeconds nrql{query dataAccountId}
  terms{operator priority threshold thresholdDuration thresholdOccurrences disableHealthStatusReporting}
  signal{aggregationWindow aggregationMethod aggregationDelay aggregationTimer evaluationDelay evaluationOffset fillOption fillValue slideBy}
  expiration{expirationDuration openViolationOnExpiration closeViolationsOnExpiration ignoreOnExpectedTermination}
  ... on AlertsNrqlBaselineCondition{baselineDirection signalSeasonality}}}}}}}"""
WORKFLOWS = """query($a:Int!,$n:String){actor{account(id:$a){aiWorkflows{workflows(cursor:$n){nextCursor entities{
  id name workflowEnabled mutingRulesHandling enrichments{id} issuesFilter{name predicates{attribute operator values}}
  destinationConfigurations{channelId notificationTriggers type}}}}}}}"""
ENTITIES = "query($q:String!){actor{entitySearch(query:$q){count}}}"


class Raw(str):
    """HCL written without quotes."""


def gql(query, **variables):
    region = os.environ.get("NEW_RELIC_REGION", "US").upper()
    if region not in HOSTS:
        sys.exit(f"NEW_RELIC_REGION must be one of {', '.join(HOSTS)}.")
    host = HOSTS[region]
    req = urllib.request.Request(f"https://{host}/graphql", json.dumps({"query": query, "variables": variables}).encode(),
                                 {"API-Key": os.environ["NEW_RELIC_API_KEY"], "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=60) as r:
        out = json.load(r)
    if out.get("errors"):
        sys.exit("New Relic error: " + "; ".join(e["message"] for e in out["errors"]))
    return out["data"]["actor"]


def pages(query, account, *path):
    cursor, items = None, []
    while True:
        node = gql(query, a=account, n=cursor)["account"]
        for p in path[:-1]:
            node = node[p]
        items += node[path[-1]]
        cursor = node.get("nextCursor")
        if not cursor:
            return items


def hcl(v, indent=2):
    if isinstance(v, Raw):
        return str(v)
    if isinstance(v, bool):
        return str(v).lower()
    if isinstance(v, (int, float)):
        return str(int(v)) if float(v).is_integer() else repr(v)
    if isinstance(v, list):
        return "[" + ", ".join(hcl(i) for i in v) + "]"
    if isinstance(v, dict):
        return "{ " + ", ".join(f"{k} = {hcl(i)}" for k, i in v.items()) + " }"
    return json.dumps(v, ensure_ascii=False).replace("${", "$${").replace("%{", "%%{")


def block(kind, label, attrs):
    head = f'{kind} "{label}" {{' if label else f"{kind} {{"
    return "\n".join([head] + [f"  {k} = {hcl(v)}" for k, v in attrs.items()] + ["}"])


def slug(text, used):
    base = re.sub(r"[^a-z0-9]+", "_", text.lower()).strip("_") or "item"
    base = base if base[0].isalpha() else "n_" + base
    name, i = base, 2
    while name in used:
        name, i = f"{base}_{i}", i + 1
    used.add(name)
    return name


def drop_defaults(attrs, defaults):
    return {k: v for k, v in attrs.items() if v is not None and v != "" and defaults.get(k, object()) != v}


def term(t):
    out = {"operator": t["operator"].lower(), "threshold": t["threshold"], "duration": t["thresholdDuration"],
           "occurrences": t["thresholdOccurrences"].lower()}
    return {k: v for k, v in out.items() if TERM_DEFAULTS.get(k) != v}


def unsupported_condition(c):
    if c["type"] not in ("STATIC", "BASELINE"):
        return f"type {c['type']}"
    if c["signal"].get("evaluationOffset") is not None:
        return "uses the deprecated evaluation offset"
    if any(t.get("disableHealthStatusReporting") for t in c["terms"]):
        return "disables health status reporting"
    if len({t["priority"] for t in c["terms"]}) != len(c["terms"]):
        return "has repeated thresholds"
    return None


def condition_attrs(c, policy_ref):
    s, e = c["signal"], c["expiration"] or {}
    timer = s["aggregationMethod"] == "EVENT_TIMER"
    attrs = {
        "policy_id": Raw(policy_ref), "name": c["name"], "description": c["description"], "enabled": c["enabled"],
        "type": c["type"].lower(), "baseline_direction": (c.get("baselineDirection") or "").lower(),
        "signal_seasonality": c.get("signalSeasonality"), "query": c["nrql"]["query"],
        "data_account_id": c["nrql"]["dataAccountId"], "title_template": c["titleTemplate"], "runbook_url": c["runbookUrl"],
        "violation_time_limit_seconds": c["violationTimeLimitSeconds"], "aggregation_window": s["aggregationWindow"],
        "aggregation_method": s["aggregationMethod"].lower(),
        "aggregation_delay": None if timer else s["aggregationDelay"], "aggregation_timer": s["aggregationTimer"] if timer else None,
        "evaluation_delay": s["evaluationDelay"], "slide_by": s["slideBy"], "fill_option": (s["fillOption"] or "none").lower(),
        "fill_value": s["fillValue"] if s["fillOption"] == "STATIC" else None, "expiration_duration": e.get("expirationDuration"),
        "open_violation_on_expiration": e.get("openViolationOnExpiration"),
        "close_violations_on_expiration": e.get("closeViolationsOnExpiration"),
        "ignore_on_expected_termination": e.get("ignoreOnExpectedTermination"),
    }
    for t in sorted(c["terms"], key=lambda t: t["priority"]):
        attrs[t["priority"].lower()] = term(t)
    return drop_defaults(attrs, CONDITION_DEFAULTS)


def unsupported_workflow(w):
    if w["enrichments"]:
        return "has enrichments"
    if len({tuple(sorted(d["notificationTriggers"] or [])) for d in w["destinationConfigurations"]}) > 1:
        return "channels have different triggers"
    return None


def workflow_attrs(w, policy_refs):
    attrs = {"name": w["name"], "enabled": w["workflowEnabled"], "muting_rules_handling": w["mutingRulesHandling"],
             "filter_name": w["issuesFilter"]["name"]}
    extra = []
    for p in w["issuesFilter"]["predicates"]:
        key = (p["attribute"], p["operator"])
        if key == ("labels.policyIds", "EXACTLY_MATCHES") and "policy_ids" not in attrs:
            attrs["policy_ids"] = [Raw(policy_refs[v]) if v in policy_refs else v for v in p["values"]]
        elif key == ("priority", "EQUAL") and "priorities" not in attrs:
            attrs["priorities"] = p["values"]
        else:
            extra.append({"attribute": p["attribute"], "operator": p["operator"], "values": p["values"]})
    if extra:
        attrs["extra_predicates"] = extra
    attrs["channel_ids"] = [d["channelId"] for d in w["destinationConfigurations"]]
    attrs["notification_triggers"] = sorted(w["destinationConfigurations"][0]["notificationTriggers"] or [])
    return drop_defaults(attrs, {"enabled": True, "muting_rules_handling": "DONT_NOTIFY_FULLY_MUTED_ISSUES",
                                 "filter_name": "issue-filter", "notification_triggers": ["ACTIVATED", "CLOSED"]})


def select_workflows(workflows, policy_ids):
    """Keep workflows that cover only the chosen policies. Report the ones shared with other policies."""
    keep, shared = [], []
    for w in workflows:
        covers = {v for p in w["issuesFilter"]["predicates"] if p["attribute"] == "labels.policyIds" for v in p["values"]}
        if covers and covers <= policy_ids:
            keep.append(w)
        elif covers & policy_ids:
            shared.append(f"workflow {w['id']} \"{w['name']}\": also covers policies outside this selection")
    return keep, shared


def render(account, policies, conditions, workflows, modules):
    """Return ({file name: text}, [skipped items])."""
    files, skipped, refs, used, stems = {}, [], {}, set(), {"workflows", "versions"}
    by_policy = {}
    for c in conditions:
        by_policy.setdefault(c["policyId"], []).append(c)
    for p in sorted(policies, key=lambda p: p["name"].lower()):
        name = slug(p["name"], used)
        refs[p["id"]] = f"module.{name}.id"
        parts = [block("module", name, {"source": f"{modules}/alert_policy", "name": p["name"], "incident_preference": p["incidentPreference"]}),
                 block("import", None, {"to": Raw(f"module.{name}.newrelic_alert_policy.this"), "id": f"{p['id']}:{account}"})]
        for c in sorted(by_policy.get(p["id"], []), key=lambda c: (c["name"].lower(), int(c["id"]))):
            why = unsupported_condition(c)
            if why:
                skipped.append(f"condition {c['id']} \"{c['name']}\" in \"{p['name']}\": {why}")
                continue
            if c["nrql"]["dataAccountId"] == account:
                c["nrql"]["dataAccountId"] = None
            cname = slug(f"{name}_{c['name']}", used)
            parts += [block("module", cname, {"source": f"{modules}/alert_condition", **condition_attrs(c, refs[p["id"]])}),
                      block("import", None, {"to": Raw(f"module.{cname}.newrelic_nrql_alert_condition.this"), "id": f"{p['id']}:{c['id']}:{c['type'].lower()}"})]
        files[f"{slug(name, stems)}.tf"] = "\n\n".join(parts) + "\n"
    parts = []
    for w in sorted(workflows, key=lambda w: w["name"].lower()):
        why = unsupported_workflow(w)
        if why:
            skipped.append(f"workflow {w['id']} \"{w['name']}\": {why}")
            continue
        name = slug(f"workflow_{w['name']}", used)
        parts += [block("module", name, {"source": f"{modules}/workflow", **workflow_attrs(w, refs)}),
                  block("import", None, {"to": Raw(f"module.{name}.newrelic_workflow.this"), "id": w["id"]})]
    if parts:
        files["workflows.tf"] = "\n\n".join(parts) + "\n"
    files["versions.tf"] = ('terraform {\n  required_version = ">= 1.5.0"\n\n  required_providers {\n    newrelic = {\n'
                            '      source  = "newrelic/newrelic"\n      version = ">= 3.61.0, < 4.0.0"\n    }\n  }\n}\n\nprovider "newrelic" {}\n')
    return files, skipped


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("out", type=pathlib.Path, help="new or empty folder for the Terraform files")
    ap.add_argument("--policy", action="append", default=[], metavar="NAME", help="only policies with this name; * is a wildcard; repeatable")
    ap.add_argument("--exclude", action="append", default=[], metavar="NAME", help="skip policies with this name; * is a wildcard; repeatable")
    ap.add_argument("--modules", default="../modules/new_relic", help="module path, relative to the output folder")
    ap.add_argument("--list", action="store_true", help="list the policies and exit without writing files")
    a = ap.parse_args()
    account = int(os.environ["NEW_RELIC_ACCOUNT_ID"])
    match = lambda n, pats: any(fnmatch.fnmatchcase(n.lower(), p.lower()) for p in pats)
    everything = pages(POLICIES, account, "alerts", "policiesSearch", "policies")
    conditions = pages(CONDITIONS, account, "alerts", "nrqlConditionsSearch", "nrqlConditions")
    policies = [p for p in everything if (not a.policy or match(p["name"], a.policy)) and not match(p["name"], a.exclude)]
    ids = {p["id"] for p in policies}
    if a.list:
        for p in sorted(policies, key=lambda p: p["name"].lower()):
            print(f"{sum(c['policyId'] == p['id'] for c in conditions):5}  {p['name']}")
        return
    if a.out.exists() and any(a.out.iterdir()):
        sys.exit(f"{a.out} is not empty.")
    workflows, shared = pages(WORKFLOWS, account, "aiWorkflows", "workflows", "entities"), []
    if a.policy or a.exclude:
        workflows, shared = select_workflows(workflows, ids)
    files, skipped = render(account, policies, [c for c in conditions if c["policyId"] in ids], workflows, a.modules.rstrip("/"))
    a.out.mkdir(parents=True, exist_ok=True)
    for name, text in files.items():
        (a.out / name).write_text(text)
    total = sum(t.count("import {") for t in files.values())
    print(f"{len(policies)} policies and {total} imports written to {a.out}")
    for s in shared + skipped:
        print("SKIPPED", s)
    entities = gql(ENTITIES, q=f"domain = 'AIOPS' AND type = 'CONDITION' AND accountId = {account}")["entitySearch"]["count"]
    if entities > len(conditions):
        print(f"NOTE: {entities - len(conditions)} conditions in this account are not NRQL conditions and were not read.")


if __name__ == "__main__":
    main()
