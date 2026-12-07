#!/bin/bash
# Double-click to start the docs viewer (serve.py) and open it in the browser. Close this window or press Ctrl+C to stop it.
cd "$(dirname "$0")" || exit 1
python3 serve.py --open
status=$?
if [ $status -ne 0 ]; then
  echo
  read -r -p "The viewer did not start (see above). Press Return to close."
fi
exit $status
