#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read USERNAME

# Obtener datos del usuario
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]
then
  # Mensaje para usuario nuevo
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  # Mensaje para usuario existente
  echo "$USER_DATA" | while IFS="|" read GAMES_PLAYED BEST_GAME
  do
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  done
fi

# Generar número secreto
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
echo "Guess the secret number between 1 and 1000:"
TRIES=0

while true
do
  read GUESS
  
  # Validar si es entero
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  else
    ((TRIES++))
    if [[ $GUESS -eq $SECRET_NUMBER ]]
    then
      echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"
      break
    elif [[ $GUESS -gt $SECRET_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  fi
done

# --- Actualizar Base de Datos ---
# Obtener juegos jugados actuales
GAMES_PLAYED=$($PSQL "SELECT games_played FROM users WHERE username='$USERNAME'")
((GAMES_PLAYED++))

# Actualizar total de juegos
UPDATE_GAMES=$($PSQL "UPDATE users SET games_played = $GAMES_PLAYED WHERE username='$USERNAME'")

# Obtener mejor récord actual
BEST_GAME=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")

# Si no tiene récord o el nuevo es mejor (menor número de intentos)
if [[ -z $BEST_GAME || $TRIES -lt $BEST_GAME ]]
then
  UPDATE_BEST=$($PSQL "UPDATE users SET best_game = $TRIES WHERE username='$USERNAME'")
fi