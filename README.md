# build J installers

release.txt has the J release number as major.minor e.g. 9.7.

build.txt has a dummy build number.
Any change to it triggers copy build to the jsoftware server.
The number itself is unimportant, e.g. just increment it for a new build.

Other files need not be changed.

## Method

In the following REL is the J release number with a 'j' prefix, e.g. j9.7.

* qtide repo builds REL/qtidedev - then manual copy to REL/qtide (this is the only manual step).

* base9 repo builds the base library in download/library/base9.tar.gz.

* jsource repo builds the JE binaries in github.com/jsoftware/jsource/releases/tag/build. Update the version number in version.txt to copy to download/jengine/REL and then run jinstall.

* jinstall repo builds the installers. Make any update to the build.txt file, then commit.

## Windows AIO installer

The Windows workflow builds one installer per architecture (`win64.exe` and
`winarm64.exe`). Both full and slim Qt payloads are included in each installer.
The options page selects the destination, full/slim/no Qt, all optional addons,
and Desktop/Start Menu shortcuts. Defaults are full Qt, all addons and shortcuts.
Required addons from the base archive remain installed even when optional addons
are not selected.

`script/getfiles.ps1 0` stages the x64 payloads; `script/getfiles.ps1 1` stages
ARM64. Run in a clean checkout with the matching Windows zip, revision.txt,
7-Zip and NSIS available, as in the workflow. Then build `install.nsi`.
`wininstall.ijs` invokes J's package manager and calls the Windows shortcut
helper after the binaries have been extracted. Optional addons require Internet
access. Silent `/S` installation uses the same defaults; NSIS `/D=` still
selects the destination.

For the first installation using this installer, prefer a clean directory or
uninstall a legacy full/slim installation first (back up user files before
uninstalling). In-place variant changes remove files listed in the two current
Qt payloads, not files from unrelated or older Qt releases. The Start Menu
folder is now fixed to the J release name.
