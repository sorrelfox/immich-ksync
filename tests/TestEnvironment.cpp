// Linked into every test binary. Keeps the suites away from the real user's files.
//
// The log sink writes to $XDG_STATE_HOME/immichksync/immichksync.log, the same file the
// installed app uses, so without this every test run appended hundreds of lines of
// stub-server failures to the user's own log, where they look like real sync failures.
//
// Test mode redirects every QStandardPaths location (state, config, data, cache) into
// ~/.qttest. It has to be on before the first log line opens the file, so it is set
// from a static constructor rather than in each suite's initTestCase. This works
// whether a suite runs under ctest or is started directly.

#include <QStandardPaths>
#include <QtCore/qconstructormacros.h>

namespace {

void enableTestMode()
{
    QStandardPaths::setTestModeEnabled(true);
}

} // namespace

Q_CONSTRUCTOR_FUNCTION(enableTestMode)
