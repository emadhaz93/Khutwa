import pathlib,tempfile,unittest
from prepare_gradle_repositories import prepare,ENDPOINTS
class RepositoryTest(unittest.TestCase):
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
            with self.assertRaises(ValueError):prepare(sdk,a,"http://untrusted.invalid")
if __name__=="__main__": unittest.main()
