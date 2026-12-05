Bundled argparse fallback for rbc::graphtoolbar

Upstream: https://github.com/georgtree/argparse
Version: 0.70
Commit: 3dbcecd19e12f5d3de05a4496b12c37ccd291efc
File: argparse.tcl (pure Tcl implementation)
License: MIT; see argparse-LICENSE.txt.

The source is retained from upstream, with the licence filename in its header
adjusted to argparse-LICENSE.txt and trailing whitespace removed. The original
copyright notices remain.

The toolbar first tries package require argparse. It uses this copy only when
argparse is not registered or installed. Failures from an installed package
are propagated. This file has no package index entry of its own, so native RBC
and rbc::vector do not load or advertise it automatically.
