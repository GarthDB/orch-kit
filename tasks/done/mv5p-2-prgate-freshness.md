STATUS: ready
HOST: local
Goal: tools/pr-gate/checks.sh (freshness check, ~lines 89-110) reports PASS when the '### pr-gate <sha> vs <base>' heading has no table rows beneath it (only the heading line is matched). Require at least one table row (a line starting with '|' after the heading) and FAIL otherwise, with a message.
Bead: none in PR text (task id mv5p.2).
In scope: tools/pr-gate/checks.sh and its existing tests (find how checks.sh is tested; add a case: heading only -> FAIL, heading plus rows -> PASS, old '(head <sha>)' form still works); mutation-check the new case.
Out of scope: other pr-gate checks, sdk/.
Constraints: no sdk/ change, no Cargo bump; changeset only if the tool is published (check the changeset linter); paste real pr-gate output in the body.
