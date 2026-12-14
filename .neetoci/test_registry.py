import json
import os
import tempfile
import unittest
from contextlib import ExitStack
from pathlib import Path
from unittest.mock import patch

import registry


class RegistryTest(unittest.TestCase):
    def setUp(self):
        # Exercise the release flow without contacting 1Password or the Registry.
        stack = ExitStack()
        self.addCleanup(stack.close)
        enter = stack.enter_context
        enter(patch.dict(os.environ, {"GH_BRANCH": "main"}, clear=True))
        self.latest = enter(patch("registry.latest"))
        self.commands = enter(patch("registry.subprocess.run"))
        self.login = enter(patch("registry.login", wraps=registry.login))
        enter(patch("registry.time.sleep"))

        directory = Path(enter(tempfile.TemporaryDirectory()))
        self.files = [directory / name / "server.json" for name in ("alpha", "beta")]
        self.servers = []
        for path in self.files:
            server = {"name": f"com.neeto/{path.parent.name}", "version": "1.0.0"}
            path.parent.mkdir()
            path.write_text(json.dumps(server))
            self.servers.append(server)
        enter(patch("registry.Path.glob", return_value=self.files))

    def test_pull_request_only_validates(self):
        os.environ["GH_PULL_REQUEST_NUMBER"] = "42"
        self.latest.return_value = None
        registry.run("validate")
        self.assertEqual([call.args[0][1] for call in self.commands.call_args_list], ["validate"] * 2)
        with self.assertRaisesRegex(ValueError, "main branch"):
            registry.run("publish")
        self.login.assert_not_called()

    def test_rejects_a_feature_branch(self):
        os.environ["GH_BRANCH"] = "feature"
        with self.assertRaisesRegex(ValueError, "main branch"):
            registry.run("publish")
        self.login.assert_not_called()

    def test_conflict_stops_whole_batch_before_login(self):
        self.latest.side_effect = [None, dict(self.servers[1], title="Old title")]
        with self.assertRaisesRegex(ValueError, "increase version"):
            registry.run("publish")
        self.login.assert_not_called()

    def test_publish_new_and_updated_listings_then_skip_on_retry(self):
        self.login.return_value = None
        previous = dict(self.servers[1], version="0.9.0")
        self.latest.side_effect = [None, previous, *self.servers, *self.servers]
        registry.run("publish")
        registry.run("publish")
        self.login.assert_called_once()
        published = [call.args[0][-1] for call in self.commands.call_args_list
                     if call.args[0][1] == "publish"]
        self.assertEqual(published, list(map(str, self.files)))

    def test_only_login_receives_the_1password_seed(self):
        os.environ["OP_SERVICE_ACCOUNT_TOKEN"] = "test-token"
        os.environ["MCP_SIGNING_KEY_REF"] = "op://Test/Registry/seed"
        self.latest.side_effect = [None, self.servers[1], self.servers[0]]
        with patch("registry.subprocess.check_output", return_value="a" * 64) as read:
            registry.run("publish")
        self.assertEqual(read.call_args.kwargs["env"]["OP_SERVICE_ACCOUNT_TOKEN"], "test-token")
        for call in self.commands.call_args_list:
            env = call.kwargs.get("env", os.environ)
            self.assertNotIn("OP_SERVICE_ACCOUNT_TOKEN", env)
            self.assertEqual("MCP_PRIVATE_KEY" in env, call.args[0][1] == "login")

    def test_verification_fails_if_latest_never_matches(self):
        self.login.return_value = None
        self.latest.return_value = None
        with self.assertRaisesRegex(ValueError, "does not match"):
            registry.run("publish")
