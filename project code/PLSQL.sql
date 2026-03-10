DELIMITER $$

DROP PROCEDURE IF EXISTS sp_reset_database$$
CREATE PROCEDURE sp_reset_database()
BEGIN
  -- Temp FK removal
  SET FOREIGN_KEY_CHECKS = 0;

  -- Delete Children first
  DELETE FROM MutantPurposes;
  DELETE FROM MutantOrigins;

  -- Delete parents
  DELETE FROM Mutants;
  DELETE FROM FunctionalPurposes;
  DELETE FROM Rankings;
  DELETE FROM MutationTypes;
  DELETE FROM OriginAnimals;

  -- Reset AUTO_INCREMENT so IDs match original inserts (1..n)
  ALTER TABLE MutantPurposes AUTO_INCREMENT = 1;
  ALTER TABLE MutantOrigins  AUTO_INCREMENT = 1;
  ALTER TABLE Mutants        AUTO_INCREMENT = 1;
  ALTER TABLE FunctionalPurposes AUTO_INCREMENT = 1;
  ALTER TABLE Rankings       AUTO_INCREMENT = 1;
  ALTER TABLE MutationTypes  AUTO_INCREMENT = 1;
  ALTER TABLE OriginAnimals  AUTO_INCREMENT = 1;

  -- OriginAnimals
  INSERT INTO OriginAnimals (commonName) VALUES
    ('Bandicoot'),
    ('Dingo'),
    ('Crocodile'),
    ('Tiger'),
    ('Komodo Dragon');

  -- MutationTypes
  INSERT INTO MutationTypes (typeName, typeDescription) VALUES
    ('Genetic', 'Gene splicing and accelerated evolution protocols'),
    ('Cybernetic', 'Mechanical augmentation and neural interface integration'),
    ('Chemical', 'Mutagenic compounds and hormone catalysts'),
    ('Psionic', 'Experimental cognitive amplification and mind-link trials');

  -- Rankings
  INSERT INTO Rankings (rankingName, rankPriority) VALUES
    ('S', 1),
    ('A', 2),
    ('B', 3),
    ('C', 4);

  -- FunctionalPurposes 
  INSERT INTO FunctionalPurposes (purposeName, purposeDescription, riskLevel) VALUES
    ('Security', 'Facility guarding', 4),
    ('Reconnaissance', 'Scouting, surveillance', 3),
    ('Heavy Labor', 'Listing and structural work', 3),
    ('Hazard Testing', 'Exposure trials', 5),
    ('Pursuit', 'Target chasing', 4);

  -- Mutants
  INSERT INTO Mutants (mutantName, mutationTypeID, rankingID, mutationSuccess, isActive, createdDate) VALUES
    ('Dingodile', 1, 2, 86.50, 1, '2026-01-12'),
    ('Tiny Tiger', 1, 2, 91.20, 1, '2025-04-05'),
    ('Ripper Roo', 3, 2, 77.40, 1, '2020-04-01'),
    ('Koala Kong', 2, 3, 71.20, 0, '2026-12-20');

  -- MutantOrigins 
  INSERT INTO MutantOrigins (mutantID, originAnimalID, isPrimaryOrigin) VALUES
    (1, 2, 1),
    (1, 3, 0),
    (2, 4, 1),
    (3, 1, 1),
    (4, 5, 1),
    (4, 4, 0);

  -- MutantPurposes 
  INSERT INTO MutantPurposes (mutantID, functionalPurposeID, assignmentRank, assignedDate, endDate) VALUES
    (1, 1, 1, '2026-01-13', NULL),
    (1, 3, 2, '2026-07-03', NULL),
    (2, 5, 1, '2020-01-08', NULL),
    (2, 2, 2, '2018-03-03', NULL),
    (3, 4, 1, '2020-11-03', '2026-01-25'),
    (4, 3, 1, '2025-12-06', '2026-01-01');

  -- Re-enabling FK check
  SET FOREIGN_KEY_CHECKS = 1;
END$$


-- Mutant CUD SP

DROP PROCEDURE IF EXISTS sp_mutants_create$$
CREATE PROCEDURE sp_mutants_create(
  IN p_mutantName VARCHAR(80),
  IN p_mutationTypeID INT,
  IN p_rankingID INT,
  IN p_mutationSuccess DECIMAL(5,2),
  IN p_isActive TINYINT,
  IN p_createdDate DATE
)
BEGIN
  INSERT INTO Mutants (mutantName, mutationTypeID, rankingID, mutationSuccess, isActive, createdDate)
  VALUES (p_mutantName, p_mutationTypeID, p_rankingID, p_mutationSuccess, p_isActive, p_createdDate);

  SELECT LAST_INSERT_ID() AS newMutantID;
END$$

DROP PROCEDURE IF EXISTS sp_mutants_read_all$$
CREATE PROCEDURE sp_mutants_read_all()
BEGIN
  SELECT
    m.mutantID AS ID,
    m.mutantName,
    m.mutationTypeID,
    m.rankingID,
    m.mutationSuccess,
    m.isActive,
    m.createdDate
  FROM Mutants m
  ORDER BY m.mutantID;
END$$

DROP PROCEDURE IF EXISTS sp_mutants_read_one$$
CREATE PROCEDURE sp_mutants_read_one(IN p_mutantID INT)
BEGIN
  SELECT
    mutantID,
    mutantName,
    mutationTypeID,
    rankingID,
    mutationSuccess,
    isActive,
    createdDate
  FROM Mutants
  WHERE mutantID = p_mutantID;
END$$

DROP PROCEDURE IF EXISTS sp_mutants_update$$
CREATE PROCEDURE sp_mutants_update(
  IN p_mutantID INT,
  IN p_mutantName VARCHAR(80),
  IN p_mutationTypeID INT,
  IN p_rankingID INT,
  IN p_mutationSuccess DECIMAL(5,2),
  IN p_isActive TINYINT,
  IN p_createdDate DATE
)
BEGIN
  UPDATE Mutants
  SET
    mutantName = p_mutantName,
    mutationTypeID = p_mutationTypeID,
    rankingID = p_rankingID,
    mutationSuccess = p_mutationSuccess,
    isActive = p_isActive,
    createdDate = p_createdDate
  WHERE mutantID = p_mutantID;
END$$

DROP PROCEDURE IF EXISTS sp_mutants_delete$$
CREATE PROCEDURE sp_mutants_delete(IN p_mutantID INT)
BEGIN
  DELETE FROM Mutants
  WHERE mutantID = p_mutantID;
END$$

DELIMITER ;