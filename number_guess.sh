#!/bin/bash

# Configuration
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
SECRET_NUMBER=$(( ( RANDOM % 1000 ) + 1 ))
NUMBER_OF_GUESSES=0

# Function to check if input is a positive integer
is_integer() {
  # Checks if the input is a positive integer (non-zero)
  [[ "$1" =~ ^[0-9]+$ ]] && [ "$1" -gt 0 ]
}

# 1. Get Username
echo "Enter your username:"
read USERNAME

# 2. Check Database for User
USER_INFO=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_INFO ]]
then
  # User not found: First-time welcome
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  GAMES_PLAYED=0
  BEST_GAME=""
else
  # User found: Welcome back message
  IFS="|" read GAMES_PLAYED BEST_GAME <<< "$USER_INFO"
  
  # Handle NULL best_game gracefully for the output message
  if [[ -z $BEST_GAME ]]
  then
    # This case should ideally not happen if a user has played, but as a safeguard
    BEST_GAME=0
  fi
  
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# 3. Start the Guessing Game
echo "Guess the secret number between 1 and 1000:"

GUESS_LOOP() {
  read GUESS
  NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))
  
  # Validate input
  if ! is_integer "$GUESS"
  then
    echo "That is not an integer, guess again:"
    GUESS_LOOP
    return # Return to prevent further execution in this recursive call
  fi
  
  # Check guess against the secret number
  if [[ $GUESS -lt $SECRET_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
    GUESS_LOOP
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
    GUESS_LOOP
  else
    # Correct guess: Game Over
    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
    
    # Update Database
    if [[ $GAMES_PLAYED -eq 0 ]]
    then
      # New user: INSERT
      INSERT_RESULT=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 1, $NUMBER_OF_GUESSES)")
    else
      # Existing user: UPDATE
      NEW_GAMES_PLAYED=$((GAMES_PLAYED + 1))
      
      # Determine new best game (if current guess is better or it's the first recorded game)
      if [[ -z $BEST_GAME || $NUMBER_OF_GUESSES -lt $BEST_GAME ]]
      then
        UPDATE_RESULT=$($PSQL "UPDATE users SET games_played=$NEW_GAMES_PLAYED, best_game=$NUMBER_OF_GUESSES WHERE username='$USERNAME'")
      else
        UPDATE_RESULT=$($PSQL "UPDATE users SET games_played=$NEW_GAMES_PLAYED WHERE username='$USERNAME'")
      fi
    fi
  fi
}

# Start the loop
GUESS_LOOP