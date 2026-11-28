-- Generated from erwin model "EMOVIES 15.2" by erwin2postgres.py
-- Runs in one transaction: if any statement fails, nothing is created.
BEGIN;

CREATE SCHEMA IF NOT EXISTS "emovies";

CREATE TABLE "emovies"."employee" (
    "employee_number" varchar(20) NOT NULL,
    "supervisor" varchar(20),
    "employee_first_name" varchar(20),
    "employee_address" varchar(20),
    "employee_phone" integer,
    "employee_address_2" varchar(20),
    "soc_sec_number" integer,
    "hire_date" date,
    "salary" integer,
    "email" varchar(20),
    "store_number" integer,
    PRIMARY KEY ("employee_number"),
    CONSTRAINT "ak1_139_employee" UNIQUE ("soc_sec_number", "employee_phone")
);
COMMENT ON TABLE "emovies"."employee" IS 'EMPLOYEE is a person that works for the VIDEO STORE';
COMMENT ON COLUMN "emovies"."employee"."employee_number" IS 'A unique number that identifies the store in which the employee works';
COMMENT ON COLUMN "emovies"."employee"."supervisor" IS 'A unique number that identifies the employee';
COMMENT ON COLUMN "emovies"."employee"."employee_first_name" IS 'Employee’s name';
COMMENT ON COLUMN "emovies"."employee"."employee_address" IS 'First line of the employee’s address';
COMMENT ON COLUMN "emovies"."employee"."employee_phone" IS 'Employee’s home phone number';
COMMENT ON COLUMN "emovies"."employee"."employee_address_2" IS 'Second line street address of the employee';
COMMENT ON COLUMN "emovies"."employee"."soc_sec_number" IS 'Social Security Number';
COMMENT ON COLUMN "emovies"."employee"."hire_date" IS 'Employee’s date of hire at the video store';
COMMENT ON COLUMN "emovies"."employee"."salary" IS 'Annual salary paid to the employee';
COMMENT ON COLUMN "emovies"."employee"."email" IS 'email';
COMMENT ON COLUMN "emovies"."employee"."store_number" IS 'A unique identifier of the video store';

CREATE TABLE "emovies"."movie" (
    "movie_number" integer NOT NULL,
    "movie_title" varchar(20),
    "movie_director" varchar(20),
    "description" varchar(20),
    "star_1_name" varchar(20),
    "rating" varchar,
    "star_2_name" varchar(20),
    "genre" varchar(2),
    "rental_rate" numeric,
    "movie_url" varchar,
    "movie_clip" bytea,
    PRIMARY KEY ("movie_number"),
    CONSTRAINT "ak1_141_movie" UNIQUE ("movie_title")
);
COMMENT ON TABLE "emovies"."movie" IS 'A MOVIE is any video that can be rented” for the entity “MOVIE';
COMMENT ON COLUMN "emovies"."movie"."movie_number" IS 'A unique number that identifies a movie';
COMMENT ON COLUMN "emovies"."movie"."movie_director" IS 'Last name of the movie’s director';
COMMENT ON COLUMN "emovies"."movie"."description" IS 'A brief description of the movie’s plot or story line';
COMMENT ON COLUMN "emovies"."movie"."star_1_name" IS 'Last name of the leading star of the movie';
COMMENT ON COLUMN "emovies"."movie"."rating" IS 'Rating associated with the movie';
COMMENT ON COLUMN "emovies"."movie"."star_2_name" IS 'Last name of the second leading star of the movie';
COMMENT ON COLUMN "emovies"."movie"."genre" IS 'The genre associated with the movie';
COMMENT ON COLUMN "emovies"."movie"."rental_rate" IS 'Amount charged for the rental of a movie';
COMMENT ON COLUMN "emovies"."movie"."movie_url" IS 'The location on the internet where the movie clip is stored';
COMMENT ON COLUMN "emovies"."movie"."movie_clip" IS 'Stored Movie clip';

CREATE TABLE "emovies"."store" (
    "store_number" integer NOT NULL,
    "store_manager" varchar(20),
    "store_address" varchar(20),
    "store_phone" integer,
    "store_city" varchar(20),
    "store_state" varchar(20),
    "store_zip_code" integer,
    "store_address_2" varchar(20),
    PRIMARY KEY ("store_number")
);
COMMENT ON TABLE "emovies"."store" IS 'A STORE is one of the MOVIE STORES where a customer can rent a movie';
COMMENT ON COLUMN "emovies"."store"."store_number" IS 'A unique identifier of the video store';
COMMENT ON COLUMN "emovies"."store"."store_manager" IS 'The employee who manages the video store';
COMMENT ON COLUMN "emovies"."store"."store_address" IS 'The first line of the street address of the store';
COMMENT ON COLUMN "emovies"."store"."store_phone" IS 'The store’s phone number';
COMMENT ON COLUMN "emovies"."store"."store_city" IS 'The city associated with the store’s address';
COMMENT ON COLUMN "emovies"."store"."store_state" IS 'The state associated with the store’s address';
COMMENT ON COLUMN "emovies"."store"."store_zip_code" IS 'The zip code associated with the store’s address';
COMMENT ON COLUMN "emovies"."store"."store_address_2" IS 'The first line of the street address of the store';

CREATE TABLE "emovies"."movie_rental_record" (
    "rental_record_date" date NOT NULL,
    "movie_copy_number" integer NOT NULL,
    "movie_number" integer NOT NULL,
    "soc_sec_number" integer NOT NULL,
    "employee_phone" integer NOT NULL,
    "customer_number" integer NOT NULL,
    "rental_date" date,
    "due_date" date,
    "rental_status" varchar(20),
    "overdue_charge" integer,
    "rental_rate" integer,
    "payment_transaction_number" integer,
    PRIMARY KEY ("rental_record_date", "movie_copy_number", "movie_number", "soc_sec_number", "employee_phone", "customer_number")
);
COMMENT ON TABLE "emovies"."movie_rental_record" IS 'A MOVIE RENTAL RECORD is a record that  is kept on every MOVIE in the STORE  on who and when a MOVIE is rented';
COMMENT ON COLUMN "emovies"."movie_rental_record"."rental_record_date" IS 'The date on which the rental transaction  is recorded';
COMMENT ON COLUMN "emovies"."movie_rental_record"."movie_copy_number" IS 'A unique number  identifying the movie copy';
COMMENT ON COLUMN "emovies"."movie_rental_record"."movie_number" IS 'A unique number that identifies a movie';
COMMENT ON COLUMN "emovies"."movie_rental_record"."soc_sec_number" IS 'Social Security Number';
COMMENT ON COLUMN "emovies"."movie_rental_record"."employee_phone" IS 'Employee’s home phone number';
COMMENT ON COLUMN "emovies"."movie_rental_record"."customer_number" IS 'A unique number associated with Customer';
COMMENT ON COLUMN "emovies"."movie_rental_record"."rental_date" IS 'The date on which the movie was rented';
COMMENT ON COLUMN "emovies"."movie_rental_record"."due_date" IS 'The date on which the  movie is due back to the store';
COMMENT ON COLUMN "emovies"."movie_rental_record"."rental_status" IS 'Rental status of the movie copy';
COMMENT ON COLUMN "emovies"."movie_rental_record"."overdue_charge" IS 'The amount owed for an overdue movie rental';
COMMENT ON COLUMN "emovies"."movie_rental_record"."rental_rate" IS 'Amount charged for the rental of a movie';
COMMENT ON COLUMN "emovies"."movie_rental_record"."payment_transaction_number" IS 'A unique number associated with the payment';

CREATE TABLE "emovies"."movie_copy" (
    "movie_copy_number" integer NOT NULL,
    "movie_number" integer NOT NULL,
    "general_condition" varchar(20),
    "movie_format" varchar(20),
    PRIMARY KEY ("movie_copy_number", "movie_number")
);
COMMENT ON TABLE "emovies"."movie_copy" IS 'A MOVIE COPY is a single copy of a MOVIE';
COMMENT ON COLUMN "emovies"."movie_copy"."movie_copy_number" IS 'A unique number  identifying the movie copy';
COMMENT ON COLUMN "emovies"."movie_copy"."movie_number" IS 'A unique number that identifies a movie';
COMMENT ON COLUMN "emovies"."movie_copy"."general_condition" IS 'code identifying the general condition of the copy of the movie';
COMMENT ON COLUMN "emovies"."movie_copy"."movie_format" IS 'Defines the format of the movie copy (i.e VHS, DVD)';

CREATE TABLE "emovies"."customer" (
    "customer_number" integer NOT NULL,
    "customer_address" varchar(20),
    "customer_city" varchar(20),
    "customer_first_name" varchar(20),
    "customer_last_name" varchar(20),
    "customer_state" varchar(20),
    "customer_zip_code" integer,
    "email" varchar,
    PRIMARY KEY ("customer_number"),
    CONSTRAINT "ak1_242_customer" UNIQUE ("customer_address")
);
COMMENT ON TABLE "emovies"."customer" IS 'A CUSTOMER is a person or organization who has rented a movie within the past year.';
COMMENT ON COLUMN "emovies"."customer"."customer_number" IS 'A unique number associated with Customer';
COMMENT ON COLUMN "emovies"."customer"."customer_address" IS 'Street address of the customer';
COMMENT ON COLUMN "emovies"."customer"."customer_city" IS 'City associated with Customer’s address';
COMMENT ON COLUMN "emovies"."customer"."customer_first_name" IS 'First name of a Customer';
COMMENT ON COLUMN "emovies"."customer"."customer_last_name" IS 'Last name of a Customer';
COMMENT ON COLUMN "emovies"."customer"."customer_state" IS 'The two-character state abbreviation associated with customer’s address';
COMMENT ON COLUMN "emovies"."customer"."customer_zip_code" IS 'zip-code associated with Customer’s address';
COMMENT ON COLUMN "emovies"."customer"."email" IS 'The email address associated with a customer';

CREATE TABLE "emovies"."customer_credit" (
    "customer_number" integer NOT NULL,
    "credit_card" integer,
    "credit_card_exp" integer,
    "status_code" varchar(20),
    PRIMARY KEY ("customer_number")
);
COMMENT ON TABLE "emovies"."customer_credit" IS 'CUSTOMER CREDIT is the status of available credit for a CUSTOMER';
COMMENT ON COLUMN "emovies"."customer_credit"."customer_number" IS 'A unique number associated with Customer';
COMMENT ON COLUMN "emovies"."customer_credit"."credit_card" IS 'A credit card number associated with Customer';
COMMENT ON COLUMN "emovies"."customer_credit"."credit_card_exp" IS 'Expiration date on the customer’s credit card';
COMMENT ON COLUMN "emovies"."customer_credit"."status_code" IS 'Payment status associated with a Customer';

CREATE TABLE "emovies"."movie_store" (
    "movie_number" integer NOT NULL,
    "store_number" integer NOT NULL,
    PRIMARY KEY ("movie_number", "store_number")
);
COMMENT ON COLUMN "emovies"."movie_store"."movie_number" IS 'A unique number that identifies a movie';
COMMENT ON COLUMN "emovies"."movie_store"."store_number" IS 'A unique identifier of the video store';

CREATE TABLE "emovies"."payment" (
    "payment_transaction_number" integer NOT NULL,
    "payment_type" char(18),
    "customer_number" integer,
    "customer_no" integer,
    "payment_amount" numeric,
    "payment_date" date,
    "payment_status" varchar(1),
    "employee_number" varchar(20),
    "check_bank_number" integer,
    "check_number" integer,
    "epay_vendor_number" integer,
    "epay_account_number" integer,
    "credit_card_number" char(18),
    "credit_card_exp" timestamp,
    "credit_card_type" char(18),
    PRIMARY KEY ("payment_transaction_number")
);
COMMENT ON TABLE "emovies"."payment" IS 'A PAYMENT is received when a customer rents a movie';
COMMENT ON COLUMN "emovies"."payment"."payment_transaction_number" IS 'A unique number associated with the payment';
COMMENT ON COLUMN "emovies"."payment"."payment_type" IS 'check, credit card, e-payment.';
COMMENT ON COLUMN "emovies"."payment"."customer_number" IS 'A unique number associated with a customer';
COMMENT ON COLUMN "emovies"."payment"."customer_no" IS 'A unique number associated with a customer';
COMMENT ON COLUMN "emovies"."payment"."payment_amount" IS 'The amount paid to rent the movie';
COMMENT ON COLUMN "emovies"."payment"."payment_date" IS 'The date on which the movie was rented';
COMMENT ON COLUMN "emovies"."payment"."payment_status" IS 'The status of the payment';
COMMENT ON COLUMN "emovies"."payment"."employee_number" IS 'A unique number that identifies the employee';
COMMENT ON COLUMN "emovies"."payment"."check_bank_number" IS 'The bank number associated with the check issued for payment';
COMMENT ON COLUMN "emovies"."payment"."epay_vendor_number" IS 'Defines the vendor associated with the customer’s electronic payment';
COMMENT ON COLUMN "emovies"."payment"."epay_account_number" IS 'Defines the customer account associated with the  electronic payment';
COMMENT ON COLUMN "emovies"."payment"."credit_card_number" IS 'The number of the customer credit card';
COMMENT ON COLUMN "emovies"."payment"."credit_card_exp" IS 'Expiration date on the customer’s credit card';

ALTER TABLE "emovies"."movie_rental_record" ADD CONSTRAINT "fk_200_movie_rental_record_employee" FOREIGN KEY ("soc_sec_number", "employee_phone") REFERENCES "emovies"."employee" ("soc_sec_number", "employee_phone");
ALTER TABLE "emovies"."movie_rental_record" ADD CONSTRAINT "fk_208_movie_rental_record_movie_copy" FOREIGN KEY ("movie_copy_number", "movie_number") REFERENCES "emovies"."movie_copy" ("movie_copy_number", "movie_number");
ALTER TABLE "emovies"."movie_copy" ADD CONSTRAINT "fk_213_movie_copy_movie" FOREIGN KEY ("movie_number") REFERENCES "emovies"."movie" ("movie_number");
ALTER TABLE "emovies"."employee" ADD CONSTRAINT "fk_221_employee_store" FOREIGN KEY ("store_number") REFERENCES "emovies"."store" ("store_number");
ALTER TABLE "emovies"."employee" ADD CONSTRAINT "fk_225_employee_employee" FOREIGN KEY ("supervisor") REFERENCES "emovies"."employee" ("employee_number");
ALTER TABLE "emovies"."movie_rental_record" ADD CONSTRAINT "fk_257_movie_rental_record_customer" FOREIGN KEY ("customer_number") REFERENCES "emovies"."customer" ("customer_number");
ALTER TABLE "emovies"."movie_rental_record" ADD CONSTRAINT "fk_271_movie_rental_record_customer_credit" FOREIGN KEY ("customer_number") REFERENCES "emovies"."customer_credit" ("customer_number");
ALTER TABLE "emovies"."movie_store" ADD CONSTRAINT "fk_328_movie_store_movie" FOREIGN KEY ("movie_number") REFERENCES "emovies"."movie" ("movie_number");
ALTER TABLE "emovies"."movie_store" ADD CONSTRAINT "fk_333_movie_store_store" FOREIGN KEY ("store_number") REFERENCES "emovies"."store" ("store_number");
ALTER TABLE "emovies"."payment" ADD CONSTRAINT "fk_353_payment_employee" FOREIGN KEY ("employee_number") REFERENCES "emovies"."employee" ("employee_number");
ALTER TABLE "emovies"."payment" ADD CONSTRAINT "fk_357_payment_customer" FOREIGN KEY ("customer_no") REFERENCES "emovies"."customer" ("customer_number");
ALTER TABLE "emovies"."payment" ADD CONSTRAINT "fk_361_payment_customer_credit" FOREIGN KEY ("customer_number") REFERENCES "emovies"."customer_credit" ("customer_number");
ALTER TABLE "emovies"."movie_rental_record" ADD CONSTRAINT "fk_365_movie_rental_record_payment" FOREIGN KEY ("payment_transaction_number") REFERENCES "emovies"."payment" ("payment_transaction_number");

-- erwin view CUSTOMER_INVOICE
CREATE VIEW "emovies"."customer_invoice" AS
SELECT
    cc."credit_card" AS "credit_card",
    cc."credit_card_exp" AS "credit_card_exp",
    cc."status_code" AS "status_code",
    c."customer_number" AS "customer_number",
    c."customer_address" AS "customer_address",
    c."email" AS "email",
    c."customer_city" AS "customer_city",
    c."customer_first_name" AS "customer_first_name",
    c."customer_last_name" AS "customer_last_name",
    c."customer_state" AS "customer_state",
    c."customer_zip_code" AS "customer_zip_code",
    mrr."rental_record_date" AS "rental_record_date",
    mrr."movie_copy_number" AS "movie_copy_number",
    mrr."movie_number" AS "movie_number",
    mrr."rental_date" AS "rental_date",
    mrr."due_date" AS "due_date",
    mrr."rental_status" AS "rental_status",
    mrr."overdue_charge" AS "overdue_charge",
    mrr."rental_rate" AS "rental_rate",
    m."movie_title" AS "movie_title",
    mrr."rental_rate" * 1.5 AS "overdue_charge_rate"
FROM "emovies"."customer_credit" cc
JOIN "emovies"."movie_rental_record" mrr ON cc."customer_number" = mrr."customer_number"
JOIN "emovies"."movie" m ON mrr."movie_number" = m."movie_number"
JOIN "emovies"."customer" c ON mrr."customer_number" = c."customer_number";
COMMENT ON COLUMN "emovies"."customer_invoice"."credit_card" IS 'A credit card number associated with Customer';
COMMENT ON COLUMN "emovies"."customer_invoice"."credit_card_exp" IS 'Expiration date on the customer’s credit card';
COMMENT ON COLUMN "emovies"."customer_invoice"."status_code" IS 'Payment status associated with a Customer';
COMMENT ON COLUMN "emovies"."customer_invoice"."customer_number" IS 'A unique number associated with Customer';
COMMENT ON COLUMN "emovies"."customer_invoice"."customer_address" IS 'Street address of the customer';
COMMENT ON COLUMN "emovies"."customer_invoice"."email" IS 'The email address associated with a customer';
COMMENT ON COLUMN "emovies"."customer_invoice"."customer_city" IS 'City associated with Customer’s address';
COMMENT ON COLUMN "emovies"."customer_invoice"."customer_first_name" IS 'First name of a Customer';
COMMENT ON COLUMN "emovies"."customer_invoice"."customer_last_name" IS 'Last name of a Customer';
COMMENT ON COLUMN "emovies"."customer_invoice"."customer_state" IS 'The two-character state abbreviation associated with customer’s address';
COMMENT ON COLUMN "emovies"."customer_invoice"."customer_zip_code" IS 'zip-code associated with Customer’s address';
COMMENT ON COLUMN "emovies"."customer_invoice"."rental_record_date" IS 'The date on which the rental transaction  is recorded';
COMMENT ON COLUMN "emovies"."customer_invoice"."movie_copy_number" IS 'A unique number  identifying the movie copy';
COMMENT ON COLUMN "emovies"."customer_invoice"."movie_number" IS 'A unique number that identifies a movie';
COMMENT ON COLUMN "emovies"."customer_invoice"."rental_date" IS 'The date on which the movie was rented';
COMMENT ON COLUMN "emovies"."customer_invoice"."due_date" IS 'The date on which the  movie is due back to the store';
COMMENT ON COLUMN "emovies"."customer_invoice"."rental_status" IS 'Rental status of the movie copy';
COMMENT ON COLUMN "emovies"."customer_invoice"."overdue_charge" IS 'The amount owed for an overdue movie rental';
COMMENT ON COLUMN "emovies"."customer_invoice"."rental_rate" IS 'Amount charged for the rental of a movie';
COMMENT ON COLUMN "emovies"."customer_invoice"."overdue_charge_rate" IS 'Derived: rental_rate * 1.5';

-- erwin view OVERDUE_NOTICE
CREATE VIEW "emovies"."overdue_notice" AS
SELECT
    cc."credit_card" AS "credit_card",
    cc."credit_card_exp" AS "credit_card_exp",
    cc."status_code" AS "status_code",
    mrr."rental_rate" * 1.5 AS "overdue_charge_rate",
    c."customer_number" AS "customer_number",
    c."customer_address" AS "customer_address",
    c."email" AS "email",
    c."customer_city" AS "customer_city",
    c."customer_first_name" AS "customer_first_name",
    c."customer_last_name" AS "customer_last_name",
    c."customer_state" AS "customer_state",
    c."customer_zip_code" AS "customer_zip_code",
    mrr."rental_record_date" AS "rental_record_date",
    mrr."movie_copy_number" AS "movie_copy_number",
    mrr."movie_number" AS "movie_number",
    mrr."rental_date" AS "rental_date",
    mrr."due_date" AS "due_date",
    mrr."rental_status" AS "rental_status",
    mrr."overdue_charge" AS "overdue_charge",
    mrr."rental_rate" AS "rental_rate"
FROM "emovies"."customer_credit" cc
JOIN "emovies"."movie_rental_record" mrr ON cc."customer_number" = mrr."customer_number"
JOIN "emovies"."customer" c ON mrr."customer_number" = c."customer_number";
COMMENT ON COLUMN "emovies"."overdue_notice"."credit_card" IS 'A credit card number associated with Customer';
COMMENT ON COLUMN "emovies"."overdue_notice"."credit_card_exp" IS 'Expiration date on the customer’s credit card';
COMMENT ON COLUMN "emovies"."overdue_notice"."status_code" IS 'Payment status associated with a Customer';
COMMENT ON COLUMN "emovies"."overdue_notice"."overdue_charge_rate" IS 'Derived: rental_rate * 1.5';
COMMENT ON COLUMN "emovies"."overdue_notice"."customer_number" IS 'A unique number associated with Customer';
COMMENT ON COLUMN "emovies"."overdue_notice"."customer_address" IS 'Street address of the customer';
COMMENT ON COLUMN "emovies"."overdue_notice"."email" IS 'The email address associated with a customer';
COMMENT ON COLUMN "emovies"."overdue_notice"."customer_city" IS 'City associated with Customer’s address';
COMMENT ON COLUMN "emovies"."overdue_notice"."customer_first_name" IS 'First name of a Customer';
COMMENT ON COLUMN "emovies"."overdue_notice"."customer_last_name" IS 'Last name of a Customer';
COMMENT ON COLUMN "emovies"."overdue_notice"."customer_state" IS 'The two-character state abbreviation associated with customer’s address';
COMMENT ON COLUMN "emovies"."overdue_notice"."customer_zip_code" IS 'zip-code associated with Customer’s address';
COMMENT ON COLUMN "emovies"."overdue_notice"."rental_record_date" IS 'The date on which the rental transaction  is recorded';
COMMENT ON COLUMN "emovies"."overdue_notice"."movie_copy_number" IS 'A unique number  identifying the movie copy';
COMMENT ON COLUMN "emovies"."overdue_notice"."movie_number" IS 'A unique number that identifies a movie';
COMMENT ON COLUMN "emovies"."overdue_notice"."rental_date" IS 'The date on which the movie was rented';
COMMENT ON COLUMN "emovies"."overdue_notice"."due_date" IS 'The date on which the  movie is due back to the store';
COMMENT ON COLUMN "emovies"."overdue_notice"."rental_status" IS 'Rental status of the movie copy';
COMMENT ON COLUMN "emovies"."overdue_notice"."overdue_charge" IS 'The amount owed for an overdue movie rental';
COMMENT ON COLUMN "emovies"."overdue_notice"."rental_rate" IS 'Amount charged for the rental of a movie';

COMMIT;
