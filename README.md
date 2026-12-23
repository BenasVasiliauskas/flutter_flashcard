# Flashcard Quiz App

A Flutter quiz app that shows questions in random order, gives instant feedback, and lets you retry the ones you got wrong.

## How it works

- Questions load from a local data file in random order
- Pick an answer from multiple choices and see right or wrong straight away
- Wrong answers go into a retry stack you can return to
- A results screen shows your correct and incorrect answers

## Tech

- Flutter / Dart

## Run it locally

```bash
git clone https://github.com/BenasVasiliauskas/[repo-name]
cd [repo-name]
flutter pub get
flutter run
```

## Possible improvements

- Save progress between sessions with local storage
- Add tests for the question-shuffling and scoring logic
