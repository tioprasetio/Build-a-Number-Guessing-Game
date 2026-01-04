#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Generate random number antara 1-1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# Prompt untuk username
echo "Enter your username:"
read USERNAME

# Cek apakah user sudah ada
USER_DATA=$($PSQL "SELECT user_id, username FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]
then
  # User baru
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  
  # Insert user baru
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
else
  # User lama
  IFS="|" read USER_ID USERNAME_DB <<< "$USER_DATA"
  
  # Get games played dan best game
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id=$USER_ID")
  
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Mulai game
echo "Guess the secret number between 1 and 1000:"
NUMBER_OF_GUESSES=0

while true
do
  read GUESS
  
  # Increment jumlah tebakan
  ((NUMBER_OF_GUESSES++))
  
  # Cek apakah input adalah integer
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi
  
  # Cek tebakan
  if [[ $GUESS -eq $SECRET_NUMBER ]]
  then
    # Benar!
    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
    
    # Simpan game ke database
    INSERT_GAME=$($PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $NUMBER_OF_GUESSES)")
    
    break
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
done