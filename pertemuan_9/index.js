const express = require('express');
const app = express();
const port = 3000;

// middleware JSON\
app.use(express.json());

// data produk
let products = [
  {
    id: 1,
    name: 'laptop',
    price: 10000000
  },
  {
    id: 2,
    name: 'mouse',
    price: 200000
  }
];

// endpoint root
app.get('/', (req, res) => {
  res.send('server api berjalan');
});

// endpoint GET
app.get('/products', (req, res) => {
  res.json(products);
});

// endpoint POST
app.post('/products', (req, res) => {
  const newproduct = {
    id: products.length + 1,
    name: req.body.name,
    price: req.body.price
  };

  products.push(newproduct);

  res.json({
    message: 'data berhasil ditambahkan',
    data: newproduct
  });
});

// endpoint PUT
app.put('/products/:id', (req, res) => {
  const id = parseInt(req.params.id);

  const product = products.find(p => p.id === id);

  if (!product) {
    return res.status(404).json({
      message: 'data tidak ditemukan'
    });
  }

  product.name = req.body.name;
  product.price = req.body.price;

  res.json({
    message: 'data berhasil diupdate',
    data: product
  });
});

// endpoint DELETE
app.delete('/products/:id', (req, res) => {
  const id = parseInt(req.params.id);

  products = products.filter(p => p.id !== id);

  res.json({
    message: 'data berhasil dihapus'
  });
});

// jalankan server
app.listen(port, () => {
  console.log(`server berjalan di port ${port}`);
});