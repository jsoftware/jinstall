#!/bin/bash
#
# copies the script into the current directory and makes zips

cp script/jinstall.sh .
cp script/jinstall.ps1 .

zip jinstall.zip jinstall.sh jinstall.ps1
zip jinstallwin.zip jinstall.ps1

ls -alrt
