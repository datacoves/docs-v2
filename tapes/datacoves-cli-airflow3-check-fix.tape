Output "../docs/how-tos/airflow/assets/airflow3-check-fix.gif"
Source "_settings.tape"
Set Height 1000
Source "_enter-code-server.tape"
Source "_balboa-airflow2.tape"

Type "datacoves airflow3-check --fix orchestrate/dags/other_examples/variable_via_secrets_manager.py"
Enter
Wait@60s /\$\s*$/
Sleep 4s
Type "clear"
Enter
Type "git --no-pager diff"
Enter
Wait@30s /\$\s*$/
Sleep 6s
