import copy, os, pathlib, sys, unittest
from unittest import mock

sys.dont_write_bytecode = True
sys.path.insert(0, str(pathlib.Path(__file__).parent.parent / "tools"))
import generate_imports as g

POLICY = {"id": "1", "name": "Team A", "incidentPreference": "PER_POLICY"}
CONDITION = {
    "id": "2", "policyId": "1", "name": "CPU", "type": "STATIC", "enabled": True, "description": None, "runbookUrl": None,
    "titleTemplate": None, "violationTimeLimitSeconds": 259200, "nrql": {"query": "SELECT 1", "dataAccountId": 9},
    "terms": [{"operator": "ABOVE", "priority": "CRITICAL", "threshold": 90.0, "thresholdDuration": 300, "thresholdOccurrences": "ALL", "disableHealthStatusReporting": False}],
    "signal": {"aggregationWindow": 60, "aggregationMethod": "EVENT_FLOW", "aggregationDelay": 120, "aggregationTimer": None,
               "evaluationDelay": None, "evaluationOffset": None, "fillOption": "NONE", "fillValue": None, "slideBy": None},
    "expiration": {"expirationDuration": None, "openViolationOnExpiration": False, "closeViolationsOnExpiration": False, "ignoreOnExpectedTermination": False},
}
WORKFLOW = {
    "id": "w", "name": "Flow", "workflowEnabled": True, "mutingRulesHandling": "NOTIFY_ALL_ISSUES", "enrichments": [],
    "issuesFilter": {"name": "f", "predicates": [
        {"attribute": "labels.policyIds", "operator": "EXACTLY_MATCHES", "values": ["1", "77"]},
        {"attribute": "state", "operator": "EQUAL", "values": ["ACTIVATED"]}]},
    "destinationConfigurations": [{"channelId": "c", "notificationTriggers": ["CLOSED", "ACTIVATED"]}],
}


def condition(**changes):
    c = copy.deepcopy(CONDITION)
    for k, v in changes.items():
        c[k] = {**c[k], **v} if isinstance(v, dict) else v
    return c


def render(conditions=(), workflows=(), policies=(POLICY,)):
    return g.render(9, list(policies), list(conditions), list(workflows), "./m")


class GenerateImports(unittest.TestCase):
    def test_escaping(self):
        self.assertEqual(g.hcl('a "b" \\ ${x} %{y}\nz'), '"a \\"b\\" \\\\ $${x} %%{y}\\nz"')
        self.assertEqual([g.hcl(v) for v in (True, 5.0, 0.25, ["a"])], ["true", "5", "0.25", '["a"]'])

    def test_defaults_are_omitted(self):
        text = render([condition()])[0]["team_a.tf"]
        self.assertIn('module "team_a_cpu"', text)
        self.assertIn("critical = { threshold = 90 }", text)
        for name in ("aggregation", "fill_option", "enabled", "data_account_id", "expiration"):
            self.assertNotIn(name, text)

    def test_import_ids(self):
        text = render([condition(type="BASELINE", baselineDirection="LOWER_ONLY")])[0]["team_a.tf"]
        self.assertIn('id = "1:9"', text)
        self.assertIn('id = "1:2:baseline"', text)
        self.assertIn('baseline_direction = "lower_only"', text)

    def test_event_timer_and_fill(self):
        text = render([condition(signal={"aggregationMethod": "EVENT_TIMER", "aggregationTimer": 90, "fillOption": "STATIC", "fillValue": 0.0})])[0]["team_a.tf"]
        self.assertIn("aggregation_timer = 90", text)
        self.assertIn("fill_value = 0", text)
        self.assertNotIn("aggregation_delay", text)

    def test_other_data_account_is_kept(self):
        self.assertIn("data_account_id = 5", render([condition(nrql={"dataAccountId": 5})])[0]["team_a.tf"])

    def test_duplicate_names(self):
        text = render([condition(), condition(id="3")])[0]["team_a.tf"]
        self.assertIn('module "team_a_cpu"', text)
        self.assertIn('module "team_a_cpu_2"', text)
        files = render(policies=[POLICY, {**POLICY, "id": "8"}])[0]
        self.assertIn("team_a_2.tf", files)

    def test_unsupported_conditions_are_reported(self):
        bad = [condition(type="OUTLIER"), condition(signal={"evaluationOffset": 3}),
               condition(terms=[{**CONDITION["terms"][0], "disableHealthStatusReporting": True}]), condition(terms=CONDITION["terms"] * 2)]
        files, skipped = render(bad)
        self.assertEqual(len(skipped), 4)
        self.assertEqual(files["team_a.tf"].count("import {"), 1)

    def test_workflow(self):
        text = render(workflows=[WORKFLOW])[0]["workflows.tf"]
        self.assertIn('policy_ids = [module.team_a.id, "77"]', text)
        self.assertIn('extra_predicates = [{ attribute = "state"', text)
        self.assertNotIn("notification_triggers", text)

    def test_unsupported_workflows_are_reported(self):
        mixed = WORKFLOW["destinationConfigurations"] + [{"channelId": "d", "notificationTriggers": ["CLOSED"]}]
        files, skipped = render(workflows=[{**WORKFLOW, "enrichments": [{"id": "e"}]}, {**WORKFLOW, "destinationConfigurations": mixed}])
        self.assertEqual(len(skipped), 2)
        self.assertNotIn("workflows.tf", files)

    def test_shared_workflows_are_reported(self):
        self.assertEqual(g.select_workflows([WORKFLOW], {"1", "77"}), ([WORKFLOW], []))
        keep, shared = g.select_workflows([WORKFLOW], {"1"})
        self.assertEqual((keep, len(shared)), ([], 1))
        self.assertEqual(g.select_workflows([WORKFLOW], {"5"}), ([], []))

    def test_regions(self):
        for region, host in (("GOV", "gov-api.newrelic.com"), ("us", "api.newrelic.com")):
            with mock.patch.dict(os.environ, NEW_RELIC_REGION=region, NEW_RELIC_API_KEY="k"), \
                    mock.patch("urllib.request.urlopen", side_effect=RuntimeError) as call:
                self.assertRaises(RuntimeError, g.gql, "q")
                self.assertEqual(call.call_args.args[0].host, host)
        with mock.patch.dict(os.environ, NEW_RELIC_REGION="MARS"):
            self.assertRaises(SystemExit, g.gql, "q")


if __name__ == "__main__":
    unittest.main()
