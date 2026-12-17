// Which book sources the app offers.
//
// Anna's Archive shut down, so the app hides it everywhere and never
// fetches its SLUM page. Its service, parsers, donation-key plumbing and
// CLI code stay in the tree behind this switch so the integration can be
// brought back without restoring deleted code.

// Project imports:
import 'package:openlib/core/slum.dart';

/// Whether the app may offer or contact Anna's Archive.
const bool annasArchiveEnabled = false;

/// Whether [service] is a mirror family the app may contact at all.
/// Disabled families are skipped by the catalogue and mirror manager.
bool isMirrorServiceEnabled(MirrorService service) =>
    service != MirrorService.annasArchive || annasArchiveEnabled;
