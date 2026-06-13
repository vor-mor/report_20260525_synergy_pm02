#!/usr/bin/env bash
set -euo pipefail

DB_HOST="192.168.1.134"
DB_PORT="5432"
DB_NAME="corpdata_06"

RESULTS_FILE="check_results.txt"
LOG_FILE="check_log.txt"

PSQL="psql -X -h ${DB_HOST} -p ${DB_PORT}"

declare -A USER_PASSWORDS=(
  [client01]="P@ss-word#1A"
  [client02]="P@ss-word#2B"
  [client03]="P@ss-word#3C"
  [client04]="P@ss-word#4D"
  [client05]="P@ss-word#5E"
)

echo "=== Проверка прав пользователей ($(date)) ===" | tee "$RESULTS_FILE"
echo "=== Лог проверки прав ($(date)) ===" > "$LOG_FILE"

log() {
  echo "[$(date '+%F %T')] $*" >> "$LOG_FILE"
}

run_expect_success() {
  local user="$1"
  local sql="$2"
  local label="$3"

  export PGPASSWORD="${USER_PASSWORDS[$user]}"
  log "EXPECT=SUCCESS USER=${user} CMD=${label} SQL=${sql}"

  if $PSQL -v ON_ERROR_STOP=1 -d "$DB_NAME" -U "$user" -c "$sql" &>> "$LOG_FILE"; then
    echo "  [$user] $label: OK" | tee -a "$RESULTS_FILE"
  else
    echo "  [$user] $label: FAIL (ожидался успех)" | tee -a "$RESULTS_FILE"
  fi

  unset PGPASSWORD
}

run_expect_denied() {
  local user="$1"
  local sql="$2"
  local label="$3"

  export PGPASSWORD="${USER_PASSWORDS[$user]}"
  log "EXPECT=DENIED USER=${user} CMD=${label} SQL=${sql}"

  local output
  set +e
  output=$($PSQL -v ON_ERROR_STOP=1 -d "$DB_NAME" -U "$user" -c "$sql" 2>&1)
  local rc=$?
  set -e

  echo "$output" >> "$LOG_FILE"

  if [[ $rc -ne 0 ]] && echo "$output" | grep -qi "permission denied"; then
    echo "  [$user] $label: DENIED_OK" | tee -a "$RESULTS_FILE"
  else
    echo "  [$user] $label: FAIL (лишнее право есть или другая ошибка)" | tee -a "$RESULTS_FILE"
  fi

  unset PGPASSWORD
}

echo "Подготовка тестовых данных через client01..." | tee -a "$RESULTS_FILE"

run_expect_success "client01" "INSERT INTO clients (name, email, reg_date) VALUES
('Иванов Иван Иванович', 'ivanov@library.local', CURRENT_DATE),
('Петрова Анна Сергеевна', 'petrova@library.local', CURRENT_DATE),
('Сидоров Олег Михайлович', 'sidorov@library.local', CURRENT_DATE),
('Кузнецова Мария Павловна', 'kuznetsova@library.local', CURRENT_DATE),
('Новиков Денис Андреевич', 'novikov@library.local', CURRENT_DATE);" "clients seed INSERT"

run_expect_success "client01" "INSERT INTO books (title, author, isbn, year, status) VALUES
('Война и мир', 'Лев Толстой', '978-5-699-12014-7', 1869, 'available'),
('Преступление и наказание', 'Фёдор Достоевский', '978-5-17-090630-4', 1866, 'available'),
('Мастер и Маргарита', 'Михаил Булгаков', '978-5-17-118366-7', 1967, 'issued'),
('Евгений Онегин', 'Александр Пушкин', '978-5-389-07425-3', 1833, 'available'),
('Герой нашего времени', 'Михаил Лермонтов', '978-5-17-083925-1', 1840, 'available');" "books seed INSERT"

echo "Тестовые данные добавлены." | tee -a "$RESULTS_FILE"

echo "" | tee -a "$RESULTS_FILE"
echo "=== Проверка client01 (должно быть: SELECT, INSERT) ===" | tee -a "$RESULTS_FILE"
run_expect_success "client01" "SELECT * FROM clients LIMIT 3;" "clients SELECT"
run_expect_success "client01" "INSERT INTO clients (name, email, reg_date) VALUES ('Тест client01','client01_test@library.local',CURRENT_DATE);" "clients INSERT"
run_expect_denied  "client01" "UPDATE clients SET email='x1@library.local' WHERE email='ivanov@library.local';" "clients UPDATE forbidden"
run_expect_denied  "client01" "DELETE FROM clients WHERE email='novikov@library.local';" "clients DELETE forbidden"

run_expect_success "client01" "SELECT * FROM books LIMIT 3;" "books SELECT"
run_expect_success "client01" "INSERT INTO books (title, author, isbn, year, status) VALUES ('Азбука','Лев Толстой','978-5-00-000001-1',1872,'available');" "books INSERT"
run_expect_denied  "client01" "UPDATE books SET status='lost' WHERE title='Война и мир';" "books UPDATE forbidden"
run_expect_denied  "client01" "DELETE FROM books WHERE title='Герой нашего времени';" "books DELETE forbidden"

echo "" | tee -a "$RESULTS_FILE"
echo "=== Проверка client02 (должно быть: SELECT, INSERT) ===" | tee -a "$RESULTS_FILE"
run_expect_success "client02" "SELECT * FROM clients LIMIT 3;" "clients SELECT"
run_expect_success "client02" "INSERT INTO clients (name, email, reg_date) VALUES ('Тест client02','client02_test@library.local',CURRENT_DATE);" "clients INSERT"
run_expect_denied  "client02" "UPDATE clients SET email='x2@library.local' WHERE email='petrova@library.local';" "clients UPDATE forbidden"
run_expect_denied  "client02" "DELETE FROM clients WHERE email='sidorov@library.local';" "clients DELETE forbidden"

run_expect_success "client02" "SELECT * FROM books LIMIT 3;" "books SELECT"
run_expect_success "client02" "INSERT INTO books (title, author, isbn, year, status) VALUES ('Дубровский','Александр Пушкин','978-5-00-000002-8',1841,'available');" "books INSERT"
run_expect_denied  "client02" "UPDATE books SET status='lost' WHERE title='Преступление и наказание';" "books UPDATE forbidden"
run_expect_denied  "client02" "DELETE FROM books WHERE title='Мастер и Маргарита';" "books DELETE forbidden"

echo "" | tee -a "$RESULTS_FILE"
echo "=== Проверка client03 (должно быть: SELECT) ===" | tee -a "$RESULTS_FILE"
run_expect_success "client03" "SELECT * FROM clients LIMIT 3;" "clients SELECT"
run_expect_denied  "client03" "INSERT INTO clients (name, email, reg_date) VALUES ('Тест client03','client03_test@library.local',CURRENT_DATE);" "clients INSERT forbidden"
run_expect_denied  "client03" "UPDATE clients SET email='x3@library.local' WHERE email='kuznetsova@library.local';" "clients UPDATE forbidden"
run_expect_denied  "client03" "DELETE FROM clients WHERE email='novikov@library.local';" "clients DELETE forbidden"

run_expect_success "client03" "SELECT * FROM books LIMIT 3;" "books SELECT"
run_expect_denied  "client03" "INSERT INTO books (title, author, isbn, year, status) VALUES ('Идиот','Фёдор Достоевский','978-5-00-000003-5',1869,'available');" "books INSERT forbidden"
run_expect_denied  "client03" "UPDATE books SET status='lost' WHERE title='Евгений Онегин';" "books UPDATE forbidden"
run_expect_denied  "client03" "DELETE FROM books WHERE title='Война и мир';" "books DELETE forbidden"

echo "" | tee -a "$RESULTS_FILE"
echo "=== Проверка client04 (должно быть: SELECT, UPDATE) ===" | tee -a "$RESULTS_FILE"
run_expect_success "client04" "SELECT * FROM clients LIMIT 3;" "clients SELECT"
run_expect_denied  "client04" "INSERT INTO clients (name, email, reg_date) VALUES ('Тест client04','client04_test@library.local',CURRENT_DATE);" "clients INSERT forbidden"
run_expect_success "client04" "UPDATE clients SET email='updated_client04@library.local' WHERE email='ivanov@library.local';" "clients UPDATE"
run_expect_denied  "client04" "DELETE FROM clients WHERE email='petrova@library.local';" "clients DELETE forbidden"

run_expect_success "client04" "SELECT * FROM books LIMIT 3;" "books SELECT"
run_expect_denied  "client04" "INSERT INTO books (title, author, isbn, year, status) VALUES ('Обломов','Иван Гончаров','978-5-00-000004-2',1859,'available');" "books INSERT forbidden"
run_expect_success "client04" "UPDATE books SET status='reserved' WHERE title='Война и мир';" "books UPDATE"
run_expect_denied  "client04" "DELETE FROM books WHERE title='Преступление и наказание';" "books DELETE forbidden"

echo "" | tee -a "$RESULTS_FILE"
echo "=== Проверка client05 (должно быть: SELECT, DELETE) ===" | tee -a "$RESULTS_FILE"
run_expect_success "client05" "SELECT * FROM clients LIMIT 3;" "clients SELECT"
run_expect_denied  "client05" "INSERT INTO clients (name, email, reg_date) VALUES ('Тест client05','client05_test@library.local',CURRENT_DATE);" "clients INSERT forbidden"
run_expect_denied  "client05" "UPDATE clients SET email='updated_client05@library.local' WHERE email='sidorov@library.local';" "clients UPDATE forbidden"
run_expect_success "client05" "DELETE FROM clients WHERE email='novikov@library.local';" "clients DELETE"

run_expect_success "client05" "SELECT * FROM books LIMIT 3;" "books SELECT"
run_expect_denied  "client05" "INSERT INTO books (title, author, isbn, year, status) VALUES ('Отцы и дети','Иван Тургенев','978-5-00-000005-9',1862,'available');" "books INSERT forbidden"
run_expect_denied  "client05" "UPDATE books SET status='archived' WHERE title='Мастер и Маргарита';" "books UPDATE forbidden"
run_expect_success "client05" "DELETE FROM books WHERE title='Герой нашего времени';" "books DELETE"

echo "" | tee -a "$RESULTS_FILE"
echo "Проверка завершена. Подробный лог: $LOG_FILE" | tee -a "$RESULTS_FILE"
