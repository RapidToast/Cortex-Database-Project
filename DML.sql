-- Selecting all Mutants --
SELECT 
 m.mutantID,
 m.mutantName,
 mt.typeName,
 r.rankingName,
 m.mutationSuccess,
 m.isActive,
 m.createdDate
FROM Mutants m
INNER JOIN MutationTypes mt 
 ON m.mutationTypeID = mt.mutationTypeID
INNER JOIN Rankings r 
 ON m.rankingID = r.rankingID
ORDER BY m.mutantName ASC;

-- Inserting New Mutant -- 
INSERT INTO Mutants 
 (mutantName, mutationTypeID, rankingID, mutationSuccess, isActive, createdDate)
VALUES 
 (@mutantNameInput, @mutationTypeIDInput, @rankingIDInput, 
 @mutationSuccessInput, @isActiveInput, @createdDateInput);

-- Update, Editing a Mutant --
UPDATE Mutants
SET 
 mutantName = @mutantNameInput,
 mutationTypeID = @mutationTypeIDInput,
 rankingID = @rankingIDInput,
 mutationSuccess = @mutationSuccessInput,
 isActive = @isActiveInput,
 createdDate = @createdDateInput
WHERE mutantID = @mutantIDInput;

-- Delete, Removing a Mutant --
DELETE FROM MutantPurposes
WHERE mutantID = @mutantIDInput;
DELETE FROM MutantOrigins
WHERE mutantID = @mutantIDInput;
DELETE FROM Mutants
WHERE mutantID = @mutantIDInput;

-- Insert, Assigning a Purpose to a Mutant -- 
INSERT INTO MutantPurposes
 (mutantID, functionalPurposeID, assignmentRank, assignedDate, endDate)
VALUES
 (@mutantIDInput, @functionalPurposeIDInput,
 @assignmentRankInput, @assignedDateInput, @endDateInput);

--Select, Viewing Assignments -- 
 SELECT
 mp.mutantPurposeID,
 m.mutantName,
 fp.purposeName,
 mp.assignmentRank,
 mp.assignedDate,
 mp.endDate
FROM MutantPurposes mp
INNER JOIN Mutants m 
 ON mp.mutantID = m.mutantID
INNER JOIN FunctionalPurposes fp
 ON mp.functionalPurposeID = fp.functionalPurposeID
ORDER BY m.mutantName ASC;