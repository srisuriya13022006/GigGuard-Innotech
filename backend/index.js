const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();
const app = express();

const authRoute = require('./routes/auth.route.js');
const apiRoute = require('./routes/api.route.js');
// const { urlencoded } = require('body-parser');
const PORT = process.env.PORT || 8080;


app.use(express.urlencoded());
app.use(express.json());
app.use(cors());

mongoose.connect(process.env.MONGO_URL)
    .then(() => { console.log('mongodb connected') })
    .catch((err) => {
        console.log(err);
    });


app.get('/hello', () => {
    console.log('hello');
    })




app.use('/api/auth', authRoute);
app.use('/api', apiRoute);


app.listen(PORT, () => {
    console.log('listening to the port 8080');
});

