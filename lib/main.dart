import 'package:flutter/material.dart';

void main() =>
    runApp(MaterialApp(debugShowCheckedModeBanner: false, home: ListaPage()));

final campos = <String, String>{
  'instrumento': 'Instrumento',
  'marca': 'Marca',
  'modelo': 'Modelo',
};

final dados = <Map<String, String>>[];

class ListaPage extends StatefulWidget {
  @override
  State<ListaPage> createState() => _ListaPageState();
}

class _ListaPageState extends State<ListaPage> {
  Future<void> abrir([int? indice]) async {
    final registro = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => FormularioPage(indice: indice)),
    );
    if (!mounted || registro == null) return;
    setState(() {
      if (indice == null) {
        dados.add(registro);
      } else {
        dados[indice] = registro;
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(centerTitle: true, title: Text('Loja de instrumentos')),
    body: ListView.builder(
      itemCount: dados.length,
      itemBuilder: (context, indice) {
        final registro = dados[indice];
        return ListTile(
          title: Text(registro['instrumento']!),
          subtitle: Text(
            'Marca: ${registro['marca']}\nModelo: ${registro['modelo']}',
          ),
          onTap: () => abrir(indice),
          trailing: IconButton(
            icon: Icon(Icons.delete),
            onPressed: () => setState(() => dados.removeAt(indice)),
          ),
        );
      },
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () => abrir(),
      child: Icon(Icons.add),
    ),
  );
}

class FormularioPage extends StatefulWidget {
  final int? indice;

  FormularioPage({this.indice});

  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  final controllers = <String, TextEditingController>{};

  @override
  void initState() {
    super.initState();
    for (final campo in campos.keys) {
      controllers[campo] = TextEditingController(
        text: widget.indice == null ? '' : dados[widget.indice!][campo],
      );
    }
  }

  void salvar() {
    final registro = controllers.map(
      (chave, controller) => MapEntry(chave, controller.text.trim()),
    );
    if (registro.values.any((valor) => valor.isEmpty)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Preencha todos os campos!')));
      return;
    }
    Navigator.pop(context, registro);
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      centerTitle: true,
      title: Text(widget.indice == null ? 'Cadastrar' : 'Editar'),
    ),
    body: SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            for (final campo in campos.entries) ...[
              TextField(
                controller: controllers[campo.key],
                decoration: InputDecoration(
                  labelText: campo.value,
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
            ],
            ElevatedButton(onPressed: salvar, child: Text('Salvar')),
          ],
        ),
      ),
    ),
  );
}
