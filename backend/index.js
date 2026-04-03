const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();
const app = express();

const authRoute = require('./routes/auth.route.js');
const { urlencoded } = require('body-parser');
const PORT = process.env.PORT || 3000;


app.use(express.urlencoded());
app.use(express.json());

mongoose.connect(process.env.MONGO_URL)
    .then(() => { console.log('mongodb connected') })
    .catch((err) => {
        console.log(err);
    });

app.listen(PORT, () => {
    console.log('listening to the port 8080');
});


app.use('/api/auth', authRoute);

