import pathlib,tempfile,unittest
from prepare_gradle_repositories import prepare,ENDPOINTS,select_endpoint
class RepositoryTest(unittest.TestCase):
    def test_probe_failure_is_advisory(self):
        calls=[]
        def unavailable(endpoint):
            calls.append(endpoint)
            return False
        self.assertEqual(select_endpoint(unavailable),(ENDPOINTS[0],False))
        self.assertEqual(calls,list(ENDPOINTS))
    def test_healthy_second_endpoint(self):
        self.assertEqual(select_endpoint(lambda e:e==ENDPOINTS[1]),(ENDPOINTS[1],True))
    def test_included_build_and_host(self):
        with tempfile.TemporaryDirectory() as t:
            root=pathlib.Path(t)
            sdk=root/"sdk"
            s=sdk/"packages/flutter_tools/gradle/settings.gradle.kts"
            s.parent.mkdir(parents=True)
            s.write_text("dependencyResolutionManagement { repositories { google(); mavenCentral() } }")
            a=root/"android";a.mkdir()
            h=a/"settings.gradle.kts"
            h.write_text("pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }")
            p=a/"build.gradle.kts";p.write_text("allprojects { repositories { google(); mavenCentral() } }")
            prepare(sdk,a,ENDPOINTS[0])
            for path in (s,h,p):
                self.assertIn(ENDPOINTS[0],path.read_text())
                self.assertNotIn("mavenCentral()",path.read_text())
            self.assertIn("gradlePluginPortal()",s.read_text())
            first=[path.read_text() for path in (s,h,p)]
            prepare(sdk,a,ENDPOINTS[0])
            self.assertEqual(first,[path.read_text() for path in (s,h,p)])
            prepare(sdk,a,ENDPOINTS[1])
            for path in (s,h,p):
                self.assertIn(ENDPOINTS[1],path.read_text())
                self.assertNotIn(ENDPOINTS[0],path.read_text())
            self.assertEqual(s.read_text().count("pluginManagement"),1)
            s.write_text("pluginManagement { repositories { mavenCentral() } }")
            with self.assertRaises(RuntimeError):prepare(sdk,a,ENDPOINTS[0])
            with self.assertRaises(ValueError):prepare(sdk,a,"http://untrusted.invalid")
if __name__=="__main__": unittest.main()
