#!/bin/sh
# R10. Dependencies point down: screens -> models -> repositories -> the world.
# Prints every file that breaks the rule; prints nothing when the layers hold.
cd "$(dirname "$0")/.." || exit 1
# main.dart is the composition root: it builds the one http.Client.
grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart -e lib/main.dart
grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api
exit 0
