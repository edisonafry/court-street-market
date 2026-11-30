/// Prototype version shown to the Admin role (Account → About).
/// Goes up by 0.1 with every push to main: run `scripts/bump-version.sh` before pushing.
/// The pre-push hook (`scripts/hooks/pre-push`) blocks a push to main that doesn't change it.
enum AppVersion {
    static let prototype = "2.2.1"
}
