#!/usr/bin/env bash
# Astro Quiz - tiny Bash astronomy quiz

set -euo pipefail

QUESTIONS=(
  "Which planet has the longest day (rotation period) compared to its year?|Mercury|Venus|Mars|Neptune|b|Venus rotates so slowly and in the opposite direction that its day is longer than its year."
  "What is a light-year a measure of?|Time|Brightness|Distance|Mass|c|A light-year is the distance light travels in one year."
  "Which of these is NOT a type of galaxy?|Spiral|Elliptical|Irregular|Triangular|d|Spiral, elliptical, and irregular are common galaxy types; triangular is not."
  "What is the name of our galaxy?|Andromeda|Milky Way|Sombrero|Whirlpool|b|We live in the Milky Way galaxy."
  "Which object is primarily responsible for tides on Earth?|The Sun|The Moon|Jupiter|Earth's rotation only|b|The Moon's gravity is the main driver of tides."
)

ask_question() {
  local number="$1"
  local raw="$2"

  IFS='|' read -r prompt opt_a opt_b opt_c opt_d correct_letter explanation <<< "$raw"

  echo
  echo "Question $number: $prompt"
  echo "  a) $opt_a"
  echo "  b) $opt_b"
  echo "  c) $opt_c"
  echo "  d) $opt_d"

  local answer
  while true; do
    read -r -p "Your answer (a/b/c/d): " answer
        # convert to lowercase (portable for older Bash)
    answer=$(printf '%s' "$answer" | tr '[:upper:]' '[:lower:]')

    if [[ "$answer" =~ ^[abcd]$ ]]; then
      break
    fi
    echo "Please enter a, b, c, or d."
  done

  if [[ "$answer" == "$correct_letter" ]]; then
    echo "✅ Correct!"
    echo "💡 $explanation"
    return 0
  else
    echo "❌ Incorrect. The correct answer is '$correct_letter'."
    echo "💡 $explanation"
    return 1
  fi
}

main() {
  echo "🚀 Welcome to the Bash Astro Quiz!"
  read -r -p "What is your name? " name
  [[ -z "${name}" ]] && name="Space Explorer"

  local total="${#QUESTIONS[@]}"
  local num_questions="$total"

  if [[ $# -ge 1 ]]; then
    if [[ "$1" =~ ^[0-9]+$ ]] && (( "$1" > 0 && "$1" <= total )); then
      num_questions="$1"
    fi
  fi

  echo
  echo "Hi $name, you'll get $num_questions question(s). Good luck!"
  echo

  local indices=()
  for ((i=0; i<total; i++)); do
    indices+=("$i")
  done

  if command -v shuf >/dev/null 2>&1; then
    mapfile -t indices < <(printf '%s\n' "${indices[@]}" | shuf)
  fi

  local score=0
  local asked=0

  for idx in "${indices[@]}"; do
    ((asked++))
    ask_question "$asked" "${QUESTIONS[$idx]}" && ((score++))
    if (( asked >= num_questions )); then
      break
    fi
  done

  echo
  echo "==================================="
  echo "Quiz complete, $name!"
  echo "Your score: $score/$num_questions"

  local percent=$(( 100 * score / num_questions ))
  if   (( percent == 100 )); then
    msg="Perfect! Future astrophysicist energy. 🌟"
  elif (( percent >= 70 )); then
    msg="Nice job! You know your space stuff. 🌌"
  elif (( percent >= 40 )); then
    msg="Not bad — keep looking up and learning. 🔭"
  else
    msg="Everyone starts somewhere. The universe is waiting. 💫"
  fi

  echo "$msg"
  echo "==================================="
}

main "$@"
