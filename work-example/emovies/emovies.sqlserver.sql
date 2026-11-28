-- Generated from erwin model "EMOVIES 15.2" by erwin2postgres.py --dialect sqlserver
-- Runs in one transaction: if any statement fails, nothing is created.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF SCHEMA_ID(N'emovies') IS NULL EXEC(N'CREATE SCHEMA "emovies"');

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
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'EMPLOYEE is a person that works for the VIDEO STORE', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number that identifies the store in which the employee works', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'employee_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number that identifies the employee', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'supervisor';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Employee’s name', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'employee_first_name';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'First line of the employee’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'employee_address';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Employee’s home phone number', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'employee_phone';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Second line street address of the employee', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'employee_address_2';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Social Security Number', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'soc_sec_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Employee’s date of hire at the video store', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'hire_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Annual salary paid to the employee', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'salary';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'email', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'email';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique identifier of the video store', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'employee', @level2type = N'COLUMN', @level2name = N'store_number';

CREATE TABLE "emovies"."movie" (
    "movie_number" integer NOT NULL,
    "movie_title" varchar(20),
    "movie_director" varchar(20),
    "description" varchar(20),
    "star_1_name" varchar(20),
    "rating" varchar(255),
    "star_2_name" varchar(20),
    "genre" varchar(2),
    "rental_rate" decimal(19,4),
    "movie_url" varchar(255),
    "movie_clip" varbinary(max),
    PRIMARY KEY ("movie_number"),
    CONSTRAINT "ak1_141_movie" UNIQUE ("movie_title")
);
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A MOVIE is any video that can be rented” for the entity “MOVIE', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number that identifies a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie', @level2type = N'COLUMN', @level2name = N'movie_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Last name of the movie’s director', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie', @level2type = N'COLUMN', @level2name = N'movie_director';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A brief description of the movie’s plot or story line', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie', @level2type = N'COLUMN', @level2name = N'description';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Last name of the leading star of the movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie', @level2type = N'COLUMN', @level2name = N'star_1_name';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Rating associated with the movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie', @level2type = N'COLUMN', @level2name = N'rating';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Last name of the second leading star of the movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie', @level2type = N'COLUMN', @level2name = N'star_2_name';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The genre associated with the movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie', @level2type = N'COLUMN', @level2name = N'genre';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Amount charged for the rental of a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie', @level2type = N'COLUMN', @level2name = N'rental_rate';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The location on the internet where the movie clip is stored', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie', @level2type = N'COLUMN', @level2name = N'movie_url';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Stored Movie clip', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie', @level2type = N'COLUMN', @level2name = N'movie_clip';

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
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A STORE is one of the MOVIE STORES where a customer can rent a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'store';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique identifier of the video store', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'store', @level2type = N'COLUMN', @level2name = N'store_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The employee who manages the video store', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'store', @level2type = N'COLUMN', @level2name = N'store_manager';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The first line of the street address of the store', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'store', @level2type = N'COLUMN', @level2name = N'store_address';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The store’s phone number', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'store', @level2type = N'COLUMN', @level2name = N'store_phone';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The city associated with the store’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'store', @level2type = N'COLUMN', @level2name = N'store_city';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The state associated with the store’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'store', @level2type = N'COLUMN', @level2name = N'store_state';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The zip code associated with the store’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'store', @level2type = N'COLUMN', @level2name = N'store_zip_code';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The first line of the street address of the store', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'store', @level2type = N'COLUMN', @level2name = N'store_address_2';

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
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A MOVIE RENTAL RECORD is a record that  is kept on every MOVIE in the STORE  on who and when a MOVIE is rented', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The date on which the rental transaction  is recorded', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'rental_record_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number  identifying the movie copy', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'movie_copy_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number that identifies a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'movie_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Social Security Number', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'soc_sec_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Employee’s home phone number', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'employee_phone';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number associated with Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'customer_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The date on which the movie was rented', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'rental_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The date on which the  movie is due back to the store', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'due_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Rental status of the movie copy', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'rental_status';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The amount owed for an overdue movie rental', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'overdue_charge';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Amount charged for the rental of a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'rental_rate';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number associated with the payment', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_rental_record', @level2type = N'COLUMN', @level2name = N'payment_transaction_number';

CREATE TABLE "emovies"."movie_copy" (
    "movie_copy_number" integer NOT NULL,
    "movie_number" integer NOT NULL,
    "general_condition" varchar(20),
    "movie_format" varchar(20),
    PRIMARY KEY ("movie_copy_number", "movie_number")
);
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A MOVIE COPY is a single copy of a MOVIE', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_copy';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number  identifying the movie copy', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_copy', @level2type = N'COLUMN', @level2name = N'movie_copy_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number that identifies a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_copy', @level2type = N'COLUMN', @level2name = N'movie_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'code identifying the general condition of the copy of the movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_copy', @level2type = N'COLUMN', @level2name = N'general_condition';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Defines the format of the movie copy (i.e VHS, DVD)', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_copy', @level2type = N'COLUMN', @level2name = N'movie_format';

CREATE TABLE "emovies"."customer" (
    "customer_number" integer NOT NULL,
    "customer_address" varchar(20),
    "customer_city" varchar(20),
    "customer_first_name" varchar(20),
    "customer_last_name" varchar(20),
    "customer_state" varchar(20),
    "customer_zip_code" integer,
    "email" varchar(255),
    PRIMARY KEY ("customer_number"),
    CONSTRAINT "ak1_242_customer" UNIQUE ("customer_address")
);
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A CUSTOMER is a person or organization who has rented a movie within the past year.', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number associated with Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer', @level2type = N'COLUMN', @level2name = N'customer_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Street address of the customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer', @level2type = N'COLUMN', @level2name = N'customer_address';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'City associated with Customer’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer', @level2type = N'COLUMN', @level2name = N'customer_city';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'First name of a Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer', @level2type = N'COLUMN', @level2name = N'customer_first_name';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Last name of a Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer', @level2type = N'COLUMN', @level2name = N'customer_last_name';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The two-character state abbreviation associated with customer’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer', @level2type = N'COLUMN', @level2name = N'customer_state';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'zip-code associated with Customer’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer', @level2type = N'COLUMN', @level2name = N'customer_zip_code';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The email address associated with a customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer', @level2type = N'COLUMN', @level2name = N'email';

CREATE TABLE "emovies"."customer_credit" (
    "customer_number" integer NOT NULL,
    "credit_card" integer,
    "credit_card_exp" integer,
    "status_code" varchar(20),
    PRIMARY KEY ("customer_number")
);
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'CUSTOMER CREDIT is the status of available credit for a CUSTOMER', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer_credit';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number associated with Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer_credit', @level2type = N'COLUMN', @level2name = N'customer_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A credit card number associated with Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer_credit', @level2type = N'COLUMN', @level2name = N'credit_card';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Expiration date on the customer’s credit card', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer_credit', @level2type = N'COLUMN', @level2name = N'credit_card_exp';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Payment status associated with a Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'customer_credit', @level2type = N'COLUMN', @level2name = N'status_code';

CREATE TABLE "emovies"."movie_store" (
    "movie_number" integer NOT NULL,
    "store_number" integer NOT NULL,
    PRIMARY KEY ("movie_number", "store_number")
);
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number that identifies a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_store', @level2type = N'COLUMN', @level2name = N'movie_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique identifier of the video store', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'movie_store', @level2type = N'COLUMN', @level2name = N'store_number';

CREATE TABLE "emovies"."payment" (
    "payment_transaction_number" integer NOT NULL,
    "payment_type" char(18),
    "customer_number" integer,
    "customer_no" integer,
    "payment_amount" decimal(19,4),
    "payment_date" date,
    "payment_status" varchar(1),
    "employee_number" varchar(20),
    "check_bank_number" integer,
    "check_number" integer,
    "epay_vendor_number" integer,
    "epay_account_number" integer,
    "credit_card_number" char(18),
    "credit_card_exp" datetime2,
    "credit_card_type" char(18),
    PRIMARY KEY ("payment_transaction_number")
);
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A PAYMENT is received when a customer rents a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number associated with the payment', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'payment_transaction_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'check, credit card, e-payment.', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'payment_type';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number associated with a customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'customer_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number associated with a customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'customer_no';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The amount paid to rent the movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'payment_amount';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The date on which the movie was rented', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'payment_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The status of the payment', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'payment_status';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number that identifies the employee', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'employee_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The bank number associated with the check issued for payment', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'check_bank_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Defines the vendor associated with the customer’s electronic payment', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'epay_vendor_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Defines the customer account associated with the  electronic payment', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'epay_account_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The number of the customer credit card', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'credit_card_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Expiration date on the customer’s credit card', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'TABLE', @level1name = N'payment', @level2type = N'COLUMN', @level2name = N'credit_card_exp';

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
EXEC(N'CREATE VIEW "emovies"."customer_invoice" AS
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
JOIN "emovies"."customer" c ON mrr."customer_number" = c."customer_number"');
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A credit card number associated with Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'credit_card';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Expiration date on the customer’s credit card', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'credit_card_exp';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Payment status associated with a Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'status_code';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number associated with Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'customer_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Street address of the customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'customer_address';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The email address associated with a customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'email';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'City associated with Customer’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'customer_city';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'First name of a Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'customer_first_name';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Last name of a Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'customer_last_name';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The two-character state abbreviation associated with customer’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'customer_state';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'zip-code associated with Customer’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'customer_zip_code';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The date on which the rental transaction  is recorded', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'rental_record_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number  identifying the movie copy', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'movie_copy_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number that identifies a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'movie_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The date on which the movie was rented', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'rental_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The date on which the  movie is due back to the store', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'due_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Rental status of the movie copy', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'rental_status';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The amount owed for an overdue movie rental', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'overdue_charge';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Amount charged for the rental of a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'rental_rate';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Derived: rental_rate * 1.5', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'customer_invoice', @level2type = N'COLUMN', @level2name = N'overdue_charge_rate';

-- erwin view OVERDUE_NOTICE
EXEC(N'CREATE VIEW "emovies"."overdue_notice" AS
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
JOIN "emovies"."customer" c ON mrr."customer_number" = c."customer_number"');
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A credit card number associated with Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'credit_card';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Expiration date on the customer’s credit card', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'credit_card_exp';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Payment status associated with a Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'status_code';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Derived: rental_rate * 1.5', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'overdue_charge_rate';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number associated with Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'customer_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Street address of the customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'customer_address';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The email address associated with a customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'email';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'City associated with Customer’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'customer_city';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'First name of a Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'customer_first_name';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Last name of a Customer', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'customer_last_name';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The two-character state abbreviation associated with customer’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'customer_state';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'zip-code associated with Customer’s address', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'customer_zip_code';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The date on which the rental transaction  is recorded', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'rental_record_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number  identifying the movie copy', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'movie_copy_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'A unique number that identifies a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'movie_number';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The date on which the movie was rented', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'rental_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The date on which the  movie is due back to the store', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'due_date';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Rental status of the movie copy', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'rental_status';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'The amount owed for an overdue movie rental', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'overdue_charge';
EXEC sys.sp_addextendedproperty @name = N'MS_Description', @value = N'Amount charged for the rental of a movie', @level0type = N'SCHEMA', @level0name = N'emovies', @level1type = N'VIEW', @level1name = N'overdue_notice', @level2type = N'COLUMN', @level2name = N'rental_rate';

COMMIT TRANSACTION;
