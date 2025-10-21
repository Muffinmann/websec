#!/usr/bin/env bash
# "#!/usr/bin/env bash" is the shebang line. "#!" instructs the kernel to run
# the rest of the file with a specific interpreter. Using "/usr/bin/env" asks
# the environment to locate "bash", which improves portability across systems
# where Bash might live in different directories.

# "set -euo pipefail" enables three defensive options all at once:
#   - "-e" (short for "errexit") tells Bash to terminate the script whenever a
#     command exits with a non-zero status. This prevents silent failures.
#   - "-u" (short for "nounset") aborts the script when referencing an unset
#     variable such as "$missing". That keeps typos from being misinterpreted as
#     empty strings.
#   - "-o pipefail" changes how pipelines behave. Normally only the exit status
#     of the final command in "cmd1 | cmd2" is reported. With pipefail enabled,
#     the pipeline fails if any command in the chain fails, not just the last
#     one. The "set" builtin accepts multiple flags so we enable all three in
#     one line.
set -euo pipefail


# The conditional below validates the argument count. "$#" expands to the number
# of positional parameters (arguments) that were provided on the command line.
# We require at least two: the target URL and the path to the wordlist. The
# double-bracket form "[[ ... ]]" is Bash's extended test syntax. Inside it,
# "-lt" performs an integer comparison ("less than"). If the condition is true,
# the body of the "if" statement executes. "then" begins that block, and "fi"
# closes it.
# Set the target URL
if [[ $# -lt 2 ]]; then
  # "echo" writes text to standard output; the redirect operator "&>" combined
  # with "2" (the file descriptor for standard error) sends the usage message to
  # stderr so calling scripts can distinguish between regular output and error
  # messages. "$0" expands to the script name as invoked by the user.
  echo "Usage: $0 <url> <wordlist>" >&2
  # "exit 1" stops execution immediately and returns status code 1 to indicate
  # failure. By convention any non-zero exit code signals an error.
  exit 1
fi

# "$1" represents the first positional parameter supplied to the script. Here
# it should hold the URL we want to submit POST requests to. We assign it to a
# descriptive variable name to avoid repeatedly referencing "$1" throughout the
# rest of the script.
url="$1"

# Set the source file where we read data from
# "$2" expands to the second positional parameter: the location of the wordlist
# file containing candidate usernames. Assigning it to "src" keeps the code
# self-documenting.
src="$2"

# This guard checks whether the file stored in "$src" exists and is readable.
# The "-r" test operator returns true when the current process has read
# permissions on the path. The logical negation "!" inverts the result. If the
# file cannot be read, we emit an explanatory message to stderr and terminate.
if [[ ! -r "$src" ]]; then
  echo "Source file '$src' is not readable" >&2
  exit 1
fi

# Read the data from 'src', the data is a list of words, one word per line
# "while" establishes a loop that continues until the "read" command signals
# end-of-file. Before calling "read" we set "IFS=" to the empty string. "IFS"
# (Internal Field Separator) defaults to whitespace and controls how Bash splits
# input into fields; clearing it ensures leading/trailing spaces in the
# usernames are preserved. The "read" builtin reads a single line each
# iteration. The "-r" flag disables escape-sequence processing so literal
# backslashes remain untouched. The loop assigns the line to the variable
# "word". The additional condition "|| [[ -n \"$word\" ]]" ensures the final
# line is processed even if the file does not end with a newline character.
# The redirect at the end ("done < \"$src\"") feeds the content of the file
# into the loop's standard input.
while IFS= read -r word || [[ -n "$word" ]]; do
  # This diagnostic "echo" shows the currently processed username candidate.
  # The quoted substitution "\"$word\"" preserves whitespace. Because of the
  # "set -u" option, "word" always exists whenever we reach this line.
  echo "testing: $word"
  # "[[ -z \"$word\" ]]" tests whether the string length is zero. The
  # short-circuit "&&" operator runs "continue" only if the test succeeds,
  # skipping blank lines without exiting the loop.
  [[ -z "$word" ]] && continue

  # The block below runs the curl command to send the POST request.
  # Run the curl command for each word in the list
  # Pipe the response to grep, filter out the line with the text 'Invalid username'
  # Allow the script to continue even if grep removes every line.
  # "curl" is the command-line HTTP client. Flags used:
  #   - "-sS" combines "silent" mode (hide progress meter) with "show errors"
  #     so we still see problems.
  #   - "-i" outputs HTTP response headers in addition to the body.
  #   - "--location" (alias "-L") automatically follows HTTP redirects.
  #   - "-X POST" forces the HTTP verb to POST even if curl would choose
  #     something else by default.
  #   - Each "-F" adds a field to a multipart/form-data body. The literal text
  #     before the equals sign declares the field name; the portion after the
  #     equals is the value. Here we set "username" to the current word and the
  #     password to the fixed placeholder "value2".
  # We use the backslash "\" at the end of each line to indicate that the
  # command continues onto the next line, keeping the long curl invocation
  # readable.
  # The output of curl is piped into "grep -q 'Invalid username'". The "-q"
  # flag makes grep operate in "quiet" mode, stopping after the first match and
  # suppressing normal output. When the string "Invalid username" is found,
  # grep exits with status 0; otherwise it returns 1. Finally, the "|| $word"
  # part runs the command stored in "$word" (which will typically fail unless
  # the word names an executable). Because of "set -e", this construction keeps
  # the script running even when grep does not find a match.
  curl -sS -i --location \
    -X POST \
    -F "username=$word" \
    -F "password=pass" \
    "$url" | grep -q 'Incorrect password' || echo "found: $word"
done < "$src"
