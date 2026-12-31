-- tables + data load

CREATE DATABASE IF NOT EXISTS f1_project;
USE f1_project;

DROP TABLE IF EXISTS pit_stops, results, races, drivers, constructors;

CREATE TABLE constructors (
    constructorId  INT PRIMARY KEY,
    constructorRef VARCHAR(255),
    name           VARCHAR(255),
    nationality    VARCHAR(255),
    url            VARCHAR(255)
);

CREATE TABLE drivers (
    driverId    INT PRIMARY KEY,
    driverRef   VARCHAR(255),
    number      INT,
    code        VARCHAR(3),
    forename    VARCHAR(255),
    surname     VARCHAR(255),
    dob         DATE,
    nationality VARCHAR(255),
    url         VARCHAR(255)
);

CREATE TABLE races (
    raceId      INT PRIMARY KEY,
    year        INT,
    round       INT,
    circuitId   INT,
    name        VARCHAR(255),
    date        DATE,
    time        TIME,
    url         VARCHAR(255),
    fp1_date    DATE,
    fp1_time    TIME,
    fp2_date    DATE,
    fp2_time    TIME,
    fp3_date    DATE,
    fp3_time    TIME,
    quali_date  DATE,
    quali_time  TIME,
    sprint_date DATE,
    sprint_time TIME
);

CREATE TABLE results (
    resultId        INT PRIMARY KEY,
    raceId          INT,
    driverId        INT,
    constructorId   INT,
    number          INT,
    grid            INT,
    position        INT,
    positionText    VARCHAR(255),
    positionOrder   INT,
    points          DECIMAL(6,2),
    laps            INT,
    time            VARCHAR(255),
    milliseconds    INT,
    fastestLap      INT,
    `rank`          INT,
    fastestLapTime  VARCHAR(255),
    fastestLapSpeed VARCHAR(255),
    statusId        INT,
    INDEX (raceId, driverId)
);

CREATE TABLE pit_stops (
    raceId       INT,
    driverId     INT,
    stop         INT,
    lap          INT,
    time         TIME,
    duration     VARCHAR(255),
    milliseconds INT,
    PRIMARY KEY (raceId, driverId, stop)
);

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/f1data/constructors.csv'
INTO TABLE constructors
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/f1data/drivers.csv'
INTO TABLE drivers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/f1data/races.csv'
INTO TABLE races
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/f1data/results.csv'
INTO TABLE results
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/f1data/pit_stops.csv'
INTO TABLE pit_stops
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
