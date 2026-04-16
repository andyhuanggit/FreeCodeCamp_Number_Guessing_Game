#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

RANDOMNUM=$((RANDOM % 1000 + 1))


echo "Enter your username:"
read USERNAME

EXISTS=$($PSQL "SELECT username FROM users WHERE username = '$USERNAME'")

if [[ -z $EXISTS ]]
then
  echo Welcome, $USERNAME! It looks like this is your first time here.

  INSERT_USER=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 0, 0)")
else
  USER_GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username='$USERNAME'")
  USER_BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")
  echo "Welcome back, $USERNAME! You have played $USER_GAMES_PLAYED games, and your best game took $USER_BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"
read USER_GUESS

GUESS_COUNT=1

while [[ $USER_GUESS -ne $RANDOMNUM ]]
do
  if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    read USER_GUESS
  fi

  if [[ $USER_GUESS -gt $RANDOMNUM ]]
  then 
    echo "It's lower than that, guess again:"
    read USER_GUESS

    ((GUESS_COUNT++))
  else
    echo "It's higher than that, guess again:"
    read USER_GUESS

    ((GUESS_COUNT++))
  fi
done

echo "You guessed it in $GUESS_COUNT tries. The secret number was $RANDOMNUM. Nice job!"

UPDATE_GAMES_PLAYED=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username = '$USERNAME'")
if [[ $GUESS_COUNT -lt $USER_BEST_GAME || $USER_BEST_GAME -eq 0 ]]
then
  UPDATE_BEST_GAME=$($PSQL "UPDATE users SET best_game = $GUESS_COUNT WHERE username = '$USERNAME'")
fi