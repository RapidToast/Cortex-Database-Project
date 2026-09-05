SET FOREIGN_KEY_CHECKS=0;
SET AUTOCOMMIT = 0;

--
-- Table structure for table OriginAnimals
--

DROP TABLE IF EXISTS OriginAnimals;
CREATE TABLE OriginAnimals (
  originAnimalID int(11) NOT NULL AUTO_INCREMENT,
  commonName varchar(55) NOT NULL,
  PRIMARY KEY (originAnimalID),
  UNIQUE (commonName)
);

--
-- Dumping data for table OriginAnimals
--

LOCK TABLES OriginAnimals WRITE;
INSERT INTO OriginAnimals (commonName)
VALUES
('Bandicoot'),
('Dingo'),
('Crocodile'),
('Tiger'),
('Komodo Dragon');
UNLOCK TABLES;

--
-- Table structure for table MutationTypes
--

DROP TABLE IF EXISTS MutationTypes;
CREATE TABLE MutationTypes (
  mutationTypeID int(11) NOT NULL AUTO_INCREMENT,
  typeName varchar(55) NOT NULL,
  typeDescription varchar(355) NULL,
  PRIMARY KEY (mutationTypeID),
  UNIQUE (typeName)
);

--
-- Dumping data for table MutationTypes
--

LOCK TABLES MutationTypes WRITE;
INSERT INTO MutationTypes (typeName, typeDescription)
VALUES
('Genetic', 'Gene splicing and accelerated evolution protocols'),
('Cybernetic', 'Mechanical augmentation and neural interface integration'),
('Chemical', 'Mutagenic compounds and hormone catalysts'),
('Psionic', 'Experimental cognitive amplification and mind-link trials');
UNLOCK TABLES;

--
-- Table structure for table Rankings
--

DROP TABLE IF EXISTS Rankings;
CREATE TABLE Rankings (
  rankingID int(11) NOT NULL AUTO_INCREMENT,
  rankingName varchar(30) NOT NULL,
  rankPriority tinyint(1) NOT NULL,
  PRIMARY KEY (rankingID),
  UNIQUE (rankingName),
  UNIQUE (rankPriority)
);

--
-- Dumping data for table Rankings
--

LOCK TABLES Rankings WRITE;
INSERT INTO Rankings (rankingName, rankPriority)
VALUES 
('S', 1),
('A', 2),
('B', 3),
('C', 4);
UNLOCK TABLES;

--
-- Table structure for table FunctionalPurposes
--

DROP TABLE IF EXISTS FunctionalPurposes;
CREATE TABLE FunctionalPurposes (
  functionalPurposeID int(11) NOT NULL AUTO_INCREMENT,
  purposeName varchar(60) NOT NULL,
  purposeDescription varchar(255) NULL,
  riskLevel tinyint(1) NOT NULL,
  PRIMARY KEY (functionalPurposeID),
  UNIQUE (purposeName)
);

--
-- Dumping data for table FunctionalPurposes
--

LOCK TABLES FunctionalPurposes WRITE;
INSERT INTO FunctionalPurposes (purposeName, purposeDescription, riskLevel)
VALUES
('Security', 'Facility guarding', 4),
('Reconnaissance', 'Scouting, surveillance', 3),
('Heavy Labor', 'Listing and structural work', 3),
('Hazard Testing', 'Exposure trials', 5),
('Pursuit', 'Target chasing', 4);
UNLOCK TABLES;

--
-- Table structure for table Mutants
--

DROP TABLE IF EXISTS Mutants;
CREATE TABLE Mutants (
  mutantID int(11) NOT NULL AUTO_INCREMENT,
  mutantName varchar(80) NOT NULL,
  mutationTypeID int(11) NOT NULL,
  rankingID int(11) NOT NULL,
  mutationSuccess decimal(5,2) NOT NULL,
  isActive tinyint(1) NOT NULL,
  createdDate date NOT NULL,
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

--
-- Dumping data for table Mutants
--

LOCK TABLES Mutants WRITE;
INSERT INTO Mutants (mutantName, mutationTypeID, rankingID, mutationSuccess, isActive, createdDate)
VALUES
('Dingodile', 1, 2, 86.50, 1, '2026-01-12'),
('Tiny Tiger', 1, 2, 91.20, 1, '2025-04-05'),
('Ripper Roo', 3, 2, 77.40, 1, '2020-04-01'),
('Koala Kong', 2, 3, 71.20, 0, '2026-12-20');
UNLOCK TABLES;

--
-- Table structure for table MutantOrigins
--

DROP TABLE IF EXISTS MutantOrigins;
CREATE TABLE MutantOrigins (
  mutantOriginID int(11) NOT NULL AUTO_INCREMENT,
  mutantID int(11) NOT NULL,
  originAnimalID int(11) NOT NULL,
  isPrimaryOrigin tinyint(1) NOT NULL DEFAULT 0,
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

--
-- Dumping data for table MutantOrigins
--

LOCK TABLES MutantOrigins WRITE;
INSERT INTO MutantOrigins (mutantID, originAnimalID, isPrimaryOrigin)
VALUES
(1, 2, 1),
(1, 3, 0),
(2, 4, 1),
(3, 1, 1),
(4, 5, 1),
(4, 4, 0);
UNLOCK TABLES;

--
-- Table structure for table MutantPurposes
--

DROP TABLE IF EXISTS MutantPurposes;
CREATE TABLE MutantPurposes (
  mutantPurposeID int(11) NOT NULL AUTO_INCREMENT,
  mutantID int(11) NOT NULL,
  functionalPurposeID int(11) NOT NULL,
  assignmentRank tinyint(1) NOT NULL,
  assignedDate date NOT NULL,
  endDate date NULL,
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

--
-- Dumping data for table MutantPurposes
--

LOCK TABLES MutantPurposes WRITE;
INSERT INTO MutantPurposes (mutantID, functionalPurposeID, assignmentRank, assignedDate, endDate)
VALUES
(1, 1, 1, '2026-01-13', NULL),
(1, 3, 2, '2026-07-03', NULL),
(2, 5, 1, '2020-01-08', NULL),
(2, 2, 2, '2018-03-03', NULL),
(3, 4, 1, '2020-11-03', '2026-01-25'),
(4, 3, 1, '2025-12-06', '2026-01-01');
UNLOCK TABLES;

SET FOREIGN_KEY_CHECKS=1;
COMMIT;
