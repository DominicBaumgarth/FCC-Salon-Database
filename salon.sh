#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

# Hauptmenü anzeigen und Service auswählen
MAIN_MENU() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  # Verfügbare Services aus der Datenbank abrufen
  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")

  # Services im Format: ID) Name ausgeben
  echo "$SERVICES" | while IFS="|" read SERVICE_ID NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  # Service-ID einlesen
  echo -e "\nWhat would you like today?"
  read SERVICE_ID_SELECTED

  # Prüfen, ob die ausgewählte Service-ID existiert
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = '$SERVICE_ID_SELECTED'" | xargs)

  if [[ -z $SERVICE_NAME ]]
  then
    # Ungültige Auswahl -> Menü erneut anzeigen
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    GET_CUSTOMER
  fi
}

# Kundendaten abrufen oder neuen Kunden anlegen
GET_CUSTOMER() {
    echo -e "\nWhat's your phone number?"
    read CUSTOMER_PHONE

    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'" | xargs)

    if [[ -z $CUSTOMER_NAME ]]
    then
        echo -e "\nI don't have a record for that phone number, what's your name?"
        read CUSTOMER_NAME

        $PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')"
    fi

    # Kunden-ID für die Terminbuchung abrufen
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'" | xargs)

    GET_TIME
}

# Terminzeit abfragen und Termin speichern
GET_TIME() {
    echo -e "\nWhat time would you like your appointment?"
    read SERVICE_TIME

    $PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')"

    echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}

# Programm starten
MAIN_MENU
