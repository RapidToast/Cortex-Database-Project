//=====================
// SETUP

const express = require('express');
const app = express();
const PORT = 45654;

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// DATABASE CONNECTION
const db = require('./database/db-connector');


// STATIC FILES

app.use(express.static('public'));


// HANDLEBARS + HELPERS

const { engine } = require('express-handlebars');
app.engine('.hbs', engine({
  extname: '.hbs',
  helpers: {
    eq: (a, b) => String(a) == String(b)
  }
}));
app.set('view engine', 'hbs');

// READ ROUTES

app.get('/', (req, res) => {
  res.render('home');
});


// MUTATION TYPES (READ + EDIT MODE)

app.get('/mutation-types', async (req, res) => {
  try {
    const [mutationTypes] = await db.query(`
      SELECT
        mutationTypeID AS ID,
        typeName AS Method,
        typeDescription AS Description
      FROM MutationTypes
      ORDER BY mutationTypeID;
    `);

    let editMutationType = null;
    if (req.query.edit) {
      const [rows] = await db.query(`
        SELECT
          mutationTypeID AS ID,
          typeName AS Method,
          typeDescription AS Description
        FROM MutationTypes
        WHERE mutationTypeID = ?;
      `, [req.query.edit]);
      editMutationType = rows.length ? rows[0] : null;
    }

    res.render('mutation-types', { mutationTypes, editMutationType });
  } catch (error) {
    console.error(error);
    res.status(500).send('Database error loading mutation types.');
  }
});

// RANKINGS (READ + EDIT MODE)

app.get('/rankings', async (req, res) => {
  try {
    const [rankings] = await db.query(`
      SELECT
        rankingID AS ID,
        rankingName AS Rank,
        rankPriority AS Priority
      FROM Rankings
      ORDER BY rankingID;
    `);

    let editRanking = null;
    if (req.query.edit) {
      const [rows] = await db.query(`
        SELECT
          rankingID AS ID,
          rankingName AS Rank,
          rankPriority AS Priority
        FROM Rankings
        WHERE rankingID = ?;
      `, [req.query.edit]);
      editRanking = rows.length ? rows[0] : null;
    }

    res.render('rankings', { rankings, editRanking });
  } catch (error) {
    console.error(error);
    res.status(500).send('Database error loading rankings.');
  }
});


// ORIGIN ANIMALS (READ + EDIT MODE)

app.get('/origin-animals', async (req, res) => {
  try {
    const [originAnimals] = await db.query(`
      SELECT
        originAnimalID AS ID,
        commonName AS Name
      FROM OriginAnimals
      ORDER BY originAnimalID;
    `);

    let editOriginAnimal = null;
    if (req.query.edit) {
      const [rows] = await db.query(`
        SELECT
          originAnimalID AS ID,
          commonName AS Name
        FROM OriginAnimals
        WHERE originAnimalID = ?;
      `, [req.query.edit]);
      editOriginAnimal = rows.length ? rows[0] : null;
    }

    res.render('origin-animals', { originAnimals, editOriginAnimal });
  } catch (error) {
    console.error(error);
    res.status(500).send('Database error loading origin animals.');
  }
});


// FUNCTIONAL PURPOSES (READ + EDIT MODE)

app.get('/functional-purposes', async (req, res) => {
  try {
    const [functionalPurposes] = await db.query(`
      SELECT
        functionalPurposeID AS ID,
        purposeName AS Purpose,
        purposeDescription AS Description
      FROM FunctionalPurposes
      ORDER BY functionalPurposeID;
    `);

    let editFunctionalPurpose = null;
    if (req.query.edit) {
      const [rows] = await db.query(`
        SELECT
          functionalPurposeID AS ID,
          purposeName AS Purpose,
          purposeDescription AS Description
        FROM FunctionalPurposes
        WHERE functionalPurposeID = ?;
      `, [req.query.edit]);
      editFunctionalPurpose = rows.length ? rows[0] : null;
    }

    res.render('functional-purposes', { functionalPurposes, editFunctionalPurpose });
  } catch (error) {
    console.error(error);
    res.status(500).send('Database error loading functional purposes.');
  }
});


// MUTANT ORIGINS (READ + EDIT MODE)

app.get('/mutant-origins', async (req, res) => {
  try {
    const [mutantOrigins] = await db.query(`
      SELECT
        mo.mutantOriginID AS ID,
        mo.mutantID AS mutantID,
        oa.originAnimalID AS originAnimalID,
        CONCAT(m.mutantName, ' (#', m.mutantID, ')') AS Mutant,
        oa.commonName AS OriginAnimal
      FROM MutantOrigins mo
      JOIN Mutants m ON mo.mutantID = m.mutantID
      JOIN OriginAnimals oa ON mo.originAnimalID = oa.originAnimalID
      ORDER BY mo.mutantOriginID;
    `);

    const [mutantsList] = await db.query(`
      SELECT mutantID AS ID, mutantName AS Name
      FROM Mutants
      ORDER BY mutantName;
    `);

    const [originAnimalsList] = await db.query(`
      SELECT originAnimalID AS ID, commonName AS Name
      FROM OriginAnimals
      ORDER BY commonName;
    `);

    let editMutantOrigin = null;
    if (req.query.edit) {
      const [rows] = await db.query(`
        SELECT mutantOriginID AS ID, mutantID, originAnimalID
        FROM MutantOrigins
        WHERE mutantOriginID = ?;
      `, [req.query.edit]);
      editMutantOrigin = rows.length ? rows[0] : null;
    }

    res.render('mutant-origins', { mutantOrigins, mutantsList, originAnimalsList, editMutantOrigin });
  } catch (error) {
    console.error(error);
    res.status(500).send('Database error loading mutant origins.');
  }
});

// MUTANT PURPOSES (READ + EDIT MODE)

app.get('/mutant-purposes', async (req, res) => {
  try {
    const [mutantPurposes] = await db.query(`
      SELECT
        mp.mutantPurposeID AS ID,
        m.mutantID AS mutantID,
        fp.functionalPurposeID AS functionalPurposeID,
        CONCAT(m.mutantName, ' (#', m.mutantID, ')') AS Mutant,
        fp.purposeName AS Purpose
      FROM MutantPurposes mp
      JOIN Mutants m ON mp.mutantID = m.mutantID
      JOIN FunctionalPurposes fp ON mp.functionalPurposeID = fp.functionalPurposeID
      ORDER BY mp.mutantPurposeID;
    `);

    const [mutantsList] = await db.query(`
      SELECT mutantID AS ID, mutantName AS Name
      FROM Mutants
      ORDER BY mutantName;
    `);

    const [functionalPurposesList] = await db.query(`
      SELECT functionalPurposeID AS ID, purposeName AS Name
      FROM FunctionalPurposes
      ORDER BY purposeName;
    `);

    let editMutantPurpose = null;
    if (req.query.edit) {
      const [rows] = await db.query(`
        SELECT mutantPurposeID AS ID, mutantID, functionalPurposeID
        FROM MutantPurposes
        WHERE mutantPurposeID = ?;
      `, [req.query.edit]);
      editMutantPurpose = rows.length ? rows[0] : null;
    }

    res.render('mutant-purposes', { mutantPurposes, mutantsList, functionalPurposesList, editMutantPurpose });
  } catch (error) {
    console.error(error);
    res.status(500).send('Database error loading mutant purposes.');
  }
});


// MUTANTS (READ + EDIT MODE)

app.get('/mutants', async (req, res) => {
  try {
    const [mutants] = await db.query(`
      SELECT
        m.mutantID AS ID,
        m.mutantName AS Name,
        m.mutationTypeID AS mutationTypeID,
        mt.typeName AS Mutation,
        m.rankingID AS rankingID,
        r.rankingName AS Rank,
        m.mutationSuccess AS Success,
        m.isActive AS isActive,
        DATE_FORMAT(m.createdDate, '%Y-%m-%d') AS Created
      FROM Mutants m
      LEFT JOIN MutationTypes mt ON m.mutationTypeID = mt.mutationTypeID
      LEFT JOIN Rankings r ON m.rankingID = r.rankingID
      ORDER BY m.mutantID;
    `);

    const [mutationTypesList] = await db.query(`
      SELECT mutationTypeID AS ID, typeName AS Name
      FROM MutationTypes
      ORDER BY typeName;
    `);

    const [rankingsList] = await db.query(`
      SELECT rankingID AS ID, rankingName AS Name
      FROM Rankings
      ORDER BY rankingName;
    `);

    let editMutant = null;
    if (req.query.edit) {
      const [rows] = await db.query(`
        SELECT
          mutantID AS ID,
          mutantName AS Name,
          mutationTypeID,
          rankingID,
          mutationSuccess AS Success,
          isActive,
          DATE_FORMAT(createdDate, '%Y-%m-%d') AS Created
        FROM Mutants
        WHERE mutantID = ?;
      `, [req.query.edit]);
      editMutant = rows.length ? rows[0] : null;
    }

    res.render('mutants', { mutants, mutationTypesList, rankingsList, editMutant });
  } catch (error) {
    console.error(error);
    res.status(500).send('Database error loading mutants.');
  }
});

// CRUD FUNCTIONS

// MUTATION TYPES CRUD

app.post('/mutation-types/add', async (req, res) => {
  try {
    const { typeName, typeDescription } = req.body;
    await db.query(
      `INSERT INTO MutationTypes (typeName, typeDescription) VALUES (?, ?);`,
      [typeName, typeDescription || null]
    );
    res.redirect('/mutation-types');
  } catch (error) {
    console.error('Error adding mutation type:', error);
    res.status(500).send('Error adding mutation type.');
  }
});

app.post('/mutation-types/update', async (req, res) => {
  try {
    const { mutationTypeID, typeName, typeDescription } = req.body;
    await db.query(
      `UPDATE MutationTypes SET typeName = ?, typeDescription = ? WHERE mutationTypeID = ?;`,
      [typeName, typeDescription || null, mutationTypeID]
    );
    res.redirect('/mutation-types');
  } catch (error) {
    console.error('Error updating mutation type:', error);
    res.status(500).send('Error updating mutation type.');
  }
});

app.post('/mutation-types/delete', async (req, res) => {
  try {
    const { mutationTypeID } = req.body;
    await db.query(`DELETE FROM MutationTypes WHERE mutationTypeID = ?;`, [mutationTypeID]);
    res.redirect('/mutation-types');
  } catch (error) {
    console.error('Error deleting mutation type:', error);
    res.status(400).send('Cannot delete — may be referenced by Mutants.');
  }
});

// RANKINGS CRUD

app.post('/rankings/add', async (req, res) => {
  try {
    const { rankingName, rankPriority } = req.body;
    await db.query(
      `INSERT INTO Rankings (rankingName, rankPriority) VALUES (?, ?);`,
      [rankingName, rankPriority]
    );
    res.redirect('/rankings');
  } catch (error) {
    console.error('Error adding ranking:', error);
    res.status(500).send('Error adding ranking.');
  }
});

app.post('/rankings/update', async (req, res) => {
  try {
    const { rankingID, rankingName, rankPriority } = req.body;
    await db.query(
      `UPDATE Rankings SET rankingName = ?, rankPriority = ? WHERE rankingID = ?;`,
      [rankingName, rankPriority, rankingID]
    );
    res.redirect('/rankings');
  } catch (error) {
    console.error('Error updating ranking:', error);
    res.status(500).send('Error updating ranking.');
  }
});

app.post('/rankings/delete', async (req, res) => {
  try {
    const { rankingID } = req.body;
    await db.query(`DELETE FROM Rankings WHERE rankingID = ?;`, [rankingID]);
    res.redirect('/rankings');
  } catch (error) {
    console.error('Error deleting ranking:', error);
    res.status(400).send('Cannot delete — may be referenced by Mutants.');
  }
});

// ORIGIN ANIMALS CRUD
app.post('/origin-animals/add', async (req, res) => {
  try {
    const { commonName } = req.body;
    await db.query(`INSERT INTO OriginAnimals (commonName) VALUES (?);`, [commonName]);
    res.redirect('/origin-animals');
  } catch (error) {
    console.error('Error adding origin animal:', error);
    res.status(500).send('Error adding origin animal.');
  }
});

app.post('/origin-animals/update', async (req, res) => {
  try {
    const { originAnimalID, commonName } = req.body;
    await db.query(`UPDATE OriginAnimals SET commonName = ? WHERE originAnimalID = ?;`, [commonName, originAnimalID]);
    res.redirect('/origin-animals');
  } catch (error) {
    console.error('Error updating origin animal:', error);
    res.status(500).send('Error updating origin animal.');
  }
});

app.post('/origin-animals/delete', async (req, res) => {
  try {
    const { originAnimalID } = req.body;
    await db.query(`DELETE FROM OriginAnimals WHERE originAnimalID = ?;`, [originAnimalID]);
    res.redirect('/origin-animals');
  } catch (error) {
    console.error('Error deleting origin animal:', error);
    res.status(400).send('Cannot delete — may be referenced in MutantOrigins.');
  }
});


//FUNCTIONAL PURPOSES CRUD

app.post('/functional-purposes/add', async (req, res) => {
  try {
    const { purposeName, purposeDescription } = req.body;
    await db.query(
      `INSERT INTO FunctionalPurposes (purposeName, purposeDescription) VALUES (?, ?);`,
      [purposeName, purposeDescription || null]
    );
    res.redirect('/functional-purposes');
  } catch (error) {
    console.error('Error adding functional purpose:', error);
    res.status(500).send('Error adding functional purpose.');
  }
});

app.post('/functional-purposes/update', async (req, res) => {
  try {
    const { functionalPurposeID, purposeName, purposeDescription } = req.body;
    await db.query(
      `UPDATE FunctionalPurposes SET purposeName = ?, purposeDescription = ? WHERE functionalPurposeID = ?;`,
      [purposeName, purposeDescription || null, functionalPurposeID]
    );
    res.redirect('/functional-purposes');
  } catch (error) {
    console.error('Error updating functional purpose:', error);
    res.status(500).send('Error updating functional purpose.');
  }
});

app.post('/functional-purposes/delete', async (req, res) => {
  try {
    const { functionalPurposeID } = req.body;
    await db.query(`DELETE FROM FunctionalPurposes WHERE functionalPurposeID = ?;`, [functionalPurposeID]);
    res.redirect('/functional-purposes');
  } catch (error) {
    console.error('Error deleting functional purpose:', error);
    res.status(400).send('Cannot delete — may be referenced in MutantPurposes.');
  }
});


// MUTANT ORIGINS CRUD

app.post('/mutant-origins/add', async (req, res) => {
  try {
    const { mutantID, originAnimalID } = req.body;
    await db.query(
      `INSERT INTO MutantOrigins (mutantID, originAnimalID) VALUES (?, ?);`,
      [mutantID, originAnimalID]
    );
    res.redirect('/mutant-origins');
  } catch (error) {
    console.error('Error adding mutant origin:', error);
    res.status(400).send('Could not add. Pair may already exist or IDs are invalid.');
  }
});

app.post('/mutant-origins/update', async (req, res) => {
  try {
    const { mutantOriginID, mutantID, originAnimalID } = req.body;
    await db.query(
      `UPDATE MutantOrigins SET mutantID = ?, originAnimalID = ? WHERE mutantOriginID = ?;`,
      [mutantID, originAnimalID, mutantOriginID]
    );
    res.redirect('/mutant-origins');
  } catch (error) {
    console.error('Error updating mutant origin:', error);
    res.status(400).send('Could not update. Pair may already exist or IDs are invalid.');
  }
});

app.post('/mutant-origins/delete', async (req, res) => {
  try {
    const { mutantOriginID } = req.body;
    await db.query(`DELETE FROM MutantOrigins WHERE mutantOriginID = ?;`, [mutantOriginID]);
    res.redirect('/mutant-origins');
  } catch (error) {
    console.error('Error deleting mutant origin:', error);
    res.status(500).send('Error deleting mutant origin.');
  }
});


// MUTANT PURPOSES CRUD

app.post('/mutant-purposes/add', async (req, res) => {
  try {
    const { mutantID, functionalPurposeID } = req.body;
    await db.query(
      `INSERT INTO MutantPurposes (mutantID, functionalPurposeID) VALUES (?, ?);`,
      [mutantID, functionalPurposeID]
    );
    res.redirect('/mutant-purposes');
  } catch (error) {
    console.error('Error adding mutant purpose:', error);
    res.status(400).send('Could not add. Pair may already exist or IDs are invalid.');
  }
});

app.post('/mutant-purposes/update', async (req, res) => {
  try {
    const { mutantPurposeID, mutantID, functionalPurposeID } = req.body;
    await db.query(
      `UPDATE MutantPurposes SET mutantID = ?, functionalPurposeID = ? WHERE mutantPurposeID = ?;`,
      [mutantID, functionalPurposeID, mutantPurposeID]
    );
    res.redirect('/mutant-purposes');
  } catch (error) {
    console.error('Error updating mutant purpose:', error);
    res.status(400).send('Could not update. Pair may already exist or IDs are invalid.');
  }
});

app.post('/mutant-purposes/delete', async (req, res) => {
  try {
    const { mutantPurposeID } = req.body;
    await db.query(`DELETE FROM MutantPurposes WHERE mutantPurposeID = ?;`, [mutantPurposeID]);
    res.redirect('/mutant-purposes');
  } catch (error) {
    console.error('Error deleting mutant purpose:', error);
    res.status(500).send('Error deleting mutant purpose.');
  }
});


// MUTANTS CRUD

app.post('/mutants/add', async (req, res) => {
  try {
    const { mutantName, mutationTypeID, rankingID, mutationSuccess, isActive, createdDate } = req.body;

    await db.query(
      `INSERT INTO Mutants (mutantName, mutationTypeID, rankingID, mutationSuccess, isActive, createdDate)
       VALUES (?, ?, ?, ?, ?, ?);`,
      [mutantName, mutationTypeID, rankingID, mutationSuccess, isActive, createdDate]
    );

    res.redirect('/mutants');
  } catch (error) {
    console.error('Error adding mutant:', error);
    res.status(400).send('Could not add mutant. Check foreign keys and required fields.');
  }
});

app.post('/mutants/update', async (req, res) => {
  try {
    const { mutantID, mutantName, mutationTypeID, rankingID, mutationSuccess, isActive, createdDate } = req.body;

    await db.query(
      `UPDATE Mutants
       SET mutantName = ?, mutationTypeID = ?, rankingID = ?, mutationSuccess = ?, isActive = ?, createdDate = ?
       WHERE mutantID = ?;`,
      [mutantName, mutationTypeID, rankingID, mutationSuccess, isActive, createdDate, mutantID]
    );

    res.redirect('/mutants');
  } catch (error) {
    console.error('Error updating mutant:', error);
    res.status(400).send('Could not update mutant. Check foreign keys and values.');
  }
});

app.post('/mutants/delete', async (req, res) => {
  try {
    const { mutantID } = req.body;
    await db.query(`DELETE FROM Mutants WHERE mutantID = ?;`, [mutantID]);
    res.redirect('/mutants');
  } catch (error) {
    console.error('Error deleting mutant:', error);
    res.status(400).send('Cannot delete — may be referenced in MutantOrigins or MutantPurposes.');
  }
});

// DATABASE RESET

app.post('/initialize-database', function(req, res) {
    const query = `CALL sp_initialize();`;
    db.pool.query(query, function(error, results) {
        if (error) {
            console.error(error);
            return res.status(500).send("Initialization failed.");
        }
        res.redirect('/'); //
    });
});


// STARTING SERVER

app.listen(PORT, () => {
  console.log(`App listening on port ${PORT}`);
});