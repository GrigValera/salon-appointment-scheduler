#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

echo "Welcome to My Salon, how can I help you?"

MAIN_MENU() {
  if [[ -n $1 ]]
  then
    echo -e "\n$1"
  fi

  # display services
  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")

  echo "$SERVICES" | while IFS="|" read SERVICE_ID SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done
}

# display main menu
MAIN_MENU

# get valid service
while true
do
  read SERVICE_ID_SELECTED

  if [[ $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
  then
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

    if [[ -n $SERVICE_NAME ]]
    then
      break
    fi
  fi

  MAIN_MENU "I could not find that service. What would you like today?"
done

# get customer phone
echo -e "\nWhat's your phone number?"
read CUSTOMER_PHONE

# escape single quotes in phone
SQL_PHONE=${CUSTOMER_PHONE//\'/\'\'}

# get customer name
CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$SQL_PHONE'")

# if customer does not exist
if [[ -z $CUSTOMER_NAME ]]
then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME

  # escape single quotes in customer name
  SQL_NAME=${CUSTOMER_NAME//\'/\'\'}

  # insert new customer
  INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$SQL_PHONE', '$SQL_NAME')") || exit 1
fi

# get customer ID
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$SQL_PHONE'")

# get appointment time
echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

# escape single quotes in appointment time
SQL_TIME=${SERVICE_TIME//\'/\'\'}

# insert appointment
INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SQL_TIME')") || exit 1

# display confirmation
echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."

exit 0