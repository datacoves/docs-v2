# Balboa, our sample repository, at the last commit before it moved to Airflow 3. Hidden from the recording; cloned
# under /tmp, so the workspace is not touched. Source it after _enter-code-server.tape.
Hide
Type `rm -rf /tmp/balboa && git clone -q https://github.com/datacoves/balboa /tmp/balboa && cd /tmp/balboa && git checkout -q 09df085; clear`
Enter
Sleep 2s
Wait@120s /^\$\s*$/
Sleep 1s
Show
