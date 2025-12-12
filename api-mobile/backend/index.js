const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
const port = 3000;

app.use(cors());
app.use(bodyParser.json());

// Simulação de banco de dados
let tarefas = [];
let id = 1;

// Rotas
app.post('/tarefas', (req, res) => {
    const tarefa = { id: id++, ...req.body };
    tarefas.push(tarefa);
    res.json(tarefa);
});

app.get('/tarefas', (req, res) => res.json(tarefas));

app.get('/tarefas/:id', (req, res) => {
    const tarefa = tarefas.find(t => t.id == req.params.id);
    if (!tarefa) return res.status(404).send('Tarefa não encontrada');
    res.json(tarefa);
});

app.put('/tarefas/:id', (req, res) => {
    const tarefa = tarefas.find(t => t.id == req.params.id);
    if (!tarefa) return res.status(404).send('Tarefa não encontrada');

    tarefa.titulo = req.body.titulo || tarefa.titulo;
    tarefa.descricao = req.body.descricao || tarefa.descricao;
    tarefa.data_entrega = req.body.data_entrega || tarefa.data_entrega;
    tarefa.status = req.body.status || tarefa.status;

    res.json(tarefa);
});

app.delete('/tarefas/:id', (req, res) => {
    tarefas = tarefas.filter(t => t.id != req.params.id);
    res.send('Tarefa deletada');
});

// Iniciar servidor
app.listen(port, () => console.log(`API rodando em http://localhost:${port}`));
