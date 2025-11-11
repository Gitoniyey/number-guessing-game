#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
echo "Enter your username:"
read USERNAME

RETURNING_USER=$(PSQL "SELECT username FROM users WHERE username = $USERNAME")
if [[ -z $RETURNING_USER ]]
then
INSERTED_USER=$($PSQL "INSERT INTO users (username) VALUES ('$USERNAME')")
echo "Welcome, $USERNAME! It looks like this is your first time here."

else
  GAMES_PLAYED=$(PSQL "SELECT COUNT (*) FROM games INNER JOIN USING(user_id) WHERE usename = $USERNAME")
  BEST GAME=$(PSQL "SELECT MIN (*guesses) FROM games INNER JOIN USING(user_id) WHERE usename = $USERNAME")
  echo GMES_PLAYED
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."

fi


echo $(( $RANDOM % 1000 + 1 ))