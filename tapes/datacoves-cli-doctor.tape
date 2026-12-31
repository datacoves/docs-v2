Output "../docs/reference/vscode/assets/datacoves-cli-doctor.gif"
Source "_settings.tape"
Set Height 720
Source "_enter-code-server.tape"
# A local cluster has a pre-release name here; show a release number instead.
Hide
Type "export DATACOVES__VERSION=6.2.202612112225; clear"
Enter
Sleep 1s
Show

Type "datacoves doctor"
Enter
Wait+Screen@120s /found\./
Sleep 8s
