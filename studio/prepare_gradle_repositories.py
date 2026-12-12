"""Use only documented Sonatype Maven Central endpoints, with TLS intact.
Patch disposable CI settings, not the committed Flutter SDK or dependencies.
"""
import os, pathlib, subprocess, sys

ENDPOINTS = ("https://repo1.maven.org/maven2", "https://repo.maven.apache.org/maven2")
PROBES = (
    "org/jetbrains/kotlin/kotlin-stdlib/1.9.24/kotlin-stdlib-1.9.24.pom",
    "org/jetbrains/kotlin/kotlin-gradle-plugin-api/1.9.24/kotlin-gradle-plugin-api-1.9.24.pom",
    "org/jetbrains/kotlin/kotlin-gradle-plugins-bom/1.9.24/kotlin-gradle-plugins-bom-1.9.24.pom",
)

def probe(endpoint):
    for path in PROBES:
        result=subprocess.run(["curl","--silent","--show-error","--fail","--location",
                               "--proto","=https","--proto-redir","=https","--max-time","25",
                               "--output",os.devnull,endpoint+"/"+path],check=False)
        if result.returncode != 0:
            return False
    return True

def select_endpoint(check=probe):
    """An HTTP probe cannot tell whether Gradle already has a valid local cache."""
    for endpoint in ENDPOINTS:
        if check(endpoint):
            return endpoint, True
    # Keep the endpoint that produced the last successful Alpha 11 build.
    # Do not add an untrusted mirror or disable TLS; Gradle is authoritative.
    return ENDPOINTS[0], False

def repository(endpoint):
    return 'maven { url = uri("'+endpoint+'") }'

def sdk_prefix(endpoint):
    return 'pluginManagement {\n    repositories {\n        '+repository(endpoint)+'\n        gradlePluginPortal()\n        google()\n    }\n}\n\n'

def restore_canonical(text):
    for endpoint in ENDPOINTS:
        text=text.replace(repository(endpoint),"mavenCentral()")
    return text

def prepare(sdk, android, endpoint):
    if endpoint not in ENDPOINTS:
        raise ValueError("Unknown repository")
    sdk_settings=sdk/"packages/flutter_tools/gradle/settings.gradle.kts"
    android_settings=android/"settings.gradle.kts"
    sdk_text=sdk_settings.read_text()
    # A Flutter cache can contain the exact prefix written by an earlier run.
    # Only undo our own known prefix; reject unknown pluginManagement blocks.
    for previous in ENDPOINTS:
        prefix=sdk_prefix(previous)
        if sdk_text.startswith(prefix):
            sdk_text=sdk_text[len(prefix):]
            break
    sdk_text=restore_canonical(sdk_text)
    host_text=restore_canonical(android_settings.read_text())
    if "pluginManagement" in sdk_text or "mavenCentral()" not in sdk_text:
        raise RuntimeError("Unexpected Flutter SDK settings; review instead of patching blindly")
    if "pluginManagement" not in host_text or "mavenCentral()" not in host_text:
        raise RuntimeError("Unexpected Android settings; review instead of patching blindly")
    repo=repository(endpoint)
    sdk_settings.write_text(sdk_prefix(endpoint)+sdk_text.replace("mavenCentral()",repo))
    android_settings.write_text(host_text.replace("mavenCentral()",repo))
    project=android/"build.gradle.kts"
    if project.is_file():
        project.write_text(restore_canonical(project.read_text()).replace("mavenCentral()",repo))
    print("Official repository:",endpoint)

def main():
    if len(sys.argv)!=3:
        raise SystemExit("Usage: prepare_gradle_repositories.py FLUTTER_ROOT ANDROID_DIR")
    # Prefer alternate canonical hostname; no unofficial mirrors or insecure HTTP.
    endpoint, healthy=select_endpoint()
    if not healthy:
        print("::warning::Both official Maven Central probes failed. Using the previously successful official endpoint and allowing Gradle to use its cache or retry.", flush=True)
    prepare(pathlib.Path(sys.argv[1]),pathlib.Path(sys.argv[2]),endpoint)

if __name__=="__main__":
    main()
