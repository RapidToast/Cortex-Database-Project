USE cs340_napuea

DELIMITER //

DROP PROCEDURE IF EXISTS sp_initialize //
CREATE PROCEDURE sp_initialize()
BEGIN

    -- Error handler: roolback if ANY SQL exception occurs
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET FOREIGN_KEY_CHECKS = 1;
    END;

    SET FOREIGN_KEY_CHECKS = 0;

    START TRANSACTION;

    -- =========================
    -- OriginAnimals
    -- =========================
    DROP TABLE IF EXISTS OriginAnimals;
    CREATE TABLE OriginAnimals (
        originAnimalID INT(11) NOT NULL AUTO_INCREMENT,
        commonName VARCHAR(55) NOT NULL,
        PRIMARY KEY (originAnimalID),
        UNIQUE (commonName)
    );

    INSERT INTO OriginAnimals (commonName)
    VALUES
        ('Bandicoot'),
        ('Dingo'),
        ('Crocodile'),
        ('Tiger'),
        ('Komodo Dragon');

    -- =========================
    -- MutationTypes
    -- =========================
    DROP TABLE IF EXISTS MutationTypes;
    CREATE TABLE MutationTypes (
        mutationTypeID INT(11) NOT NULL AUTO_INCREMENT,
        typeName VARCHAR(55) NOT NULL,
        typeDescription VARCHAR(355) NULL,
        PRIMARY KEY (mutationTypeID),
        UNIQUE (typeName)
    );

    INSERT INTO MutationTypes (typeName, typeDescription)
    VALUES
        ('Genetic', 'Gene splicing and accelerated evolution protocols'),
        ('Cybernetic', 'Mechanical augmentation and neural interface integration'),
        ('Chemical', 'Mutagenic compounds and hormone catalysts'),
        ('Psionic', 'Experimental cognitive amplification and mind-link trials');

    -- =========================
    -- Rankings
    -- =========================
    DROP TABLE IF EXISTS Rankings;
    CREATE TABLE Rankings (
        rankingID INT(11) NOT NULL AUTO_INCREMENT,
        rankingName VARCHAR(30) NOT NULL,
        rankPriority TINYINT(1) NOT NULL,
        PRIMARY KEY (rankingID),
        UNIQUE (rankingName),
        UNIQUE (rankPriority)
    );

    INSERT INTO Rankings (rankingName, rankPriority)
    VALUES
        ('S', 1),
        ('A', 2),
        ('B', 3),
        ('C', 4);

    -- =========================
    -- FunctionalPurposes
    -- =========================
    DROP TABLE IF EXISTS FunctionalPurposes;
    CREATE TABLE FunctionalPurposes (
        functionalPurposeID INT(11) NOT NULL AUTO_INCREMENT,
        purposeName VARCHAR(60) NOT NULL,
        purposeDescription VARCHAR(255) NULL,
        riskLevel TINYINT(1) NOT NULL,
        PRIMARY KEY (functionalPurposeID),
        UNIQUE (purposeName)
    );

    INSERT INTO FunctionalPurposes (purposeName, purposeDescription, riskLevel)
    VALUES
        ('Security', 'Facility guarding', 4),
        ('Reconnaissance', 'Scouting, surveillance', 3),
        ('Heavy Labor', 'Lifting and structural work', 3),
        ('Hazard Testing', 'Exposure trials', 5),
        ('Pursuit', 'Target chasing', 4);

    -- =========================
    -- Mutants
    -- =========================
    DROP TABLE IF EXISTS Mutants;
    CREATE TABLE Mutants (
        mutantID INT(11) NOT NULL AUTO_INCREMENT,
        mutantName VARCHAR(80) NOT NULL,
        mutationTypeID INT(11) NOT NULL,
        rankingID INT(11) NOT NULL,
        mutationSuccess DECIMAL(5,2) NOT NULL,
        isActive TINYINT(1) NOT NULL,
        createdDate DATE NOT NULL,
        PRIMARY KEY (mutantID),
        UNIQUE (mutantName),
        FOREIGN KEY (mutationTypeID)
            REFERENCES MutationTypes(mutationTypeID)
            ON DELETE RESTRICT
            ON UPDATE CASCADE,
        FOREIGN KEY (rankingID)
            REFERENCES Rankings(rankingID)
            ON DELETE RESTRICT
            ON UPDATE CASCADE
    );

    INSERT INTO Mutants (mutantName, mutationTypeID, rankingID, mutationSuccess, isActive, createdDate)
    VALUES
        ('Dingodile', 1, 2, 86.50, 1, '2026-01-12'),
        ('Tiny Tiger', 1, 2, 91.20, 1, '2025-04-05'),
        ('Ripper Roo', 3, 2, 77.40, 1, '2020-04-01'),
        ('Koala Kong', 2, 3, 71.20, 0, '2026-12-20');

    -- =========================
    -- MutantOrigins
    -- =========================
    DROP TABLE IF EXISTS MutantOrigins;
    CREATE TABLE MutantOrigins (
        mutantOriginID INT(11) NOT NULL AUTO_INCREMENT,
        mutantID INT(11) NOT NULL,
        originAnimalID INT(11) NOT NULL,
        isPrimaryOrigin TINYINT(1) NOT NULL DEFAULT 0,
        PRIMARY KEY (mutantOriginID),
        UNIQUE (mutantID, originAnimalID),
        FOREIGN KEY (mutantID)
            REFERENCES Mutants(mutantID)
            ON DELETE CASCADE
            ON UPDATE CASCADE,
        FOREIGN KEY (originAnimalID)
            REFERENCES OriginAnimals(originAnimalID)
            ON DELETE CASCADE
            ON UPDATE CASCADE
    );

    INSERT INTO MutantOrigins (mutantID, originAnimalID, isPrimaryOrigin)
    VALUES
        (1, 2, 1),
        (1, 3, 0),
        (2, 4, 1),
        (3, 1, 1),
        (4, 5, 1),
        (4, 4, 0);

    -- =========================
    -- MutantPurposes
    -- =========================
    DROP TABLE IF EXISTS MutantPurposes;
    CREATE TABLE MutantPurposes (
        mutantPurposeID INT(11) NOT NULL AUTO_INCREMENT,
        mutantID INT(11) NOT NULL,
        functionalPurposeID INT(11) NOT NULL,
        assignmentRank TINYINT(1) NOT NULL,
        assignedDate DATE NOT NULL,
        endDate DATE NULL,
        PRIMARY KEY (mutantPurposeID),
        FOREIGN KEY (mutantID)
            REFERENCES Mutants(mutantID)
            ON DELETE CASCADE
            ON UPDATE CASCADE,
        FOREIGN KEY (functionalPurposeID)
            REFERENCES FunctionalPurposes(functionalPurposeID)
            ON DELETE CASCADE
            ON UPDATE CASCADE
    );

    INSERT INTO MutantPurposes (mutantID, functionalPurposeID, assignmentRank, assignedDate, endDate)
    VALUES
        (1, 1, 1, '2026-01-13', NULL),
        (1, 3, 2, '2026-07-03', NULL),
        (2, 5, 1, '2020-01-08', NULL),
        (2, 2, 2, '2018-03-03', NULL),
        (3, 4, 1, '2020-11-03', '2026-01-25'),
        (4, 3, 1, '2025-12-06', '2026-01-01');

    COMMIT;

    SET FOREIGN_KEY_CHECKS = 1;

END //

DELIMITER ;