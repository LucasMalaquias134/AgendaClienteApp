import 'package:agendacliente/ajudantes/appbargeral.dart';
import 'package:agendacliente/ajudantes/cores.dart';
import 'package:agendacliente/ajudantes/textfieldajudante.dart';
import 'package:agendacliente/controle/agendaController.dart';
import 'package:agendacliente/controle/clientesController.dart';
import 'package:agendacliente/controle/servicosController.dart';
import 'package:agendacliente/modelo/classes/agendamento.dart';
import 'package:agendacliente/modelo/classes/clientes.dart';
import 'package:agendacliente/modelo/classes/servicos.dart';
import 'package:agendacliente/modelo/singleton.dart';
import 'package:agendacliente/pages/agendaDetalhadamente.dart';
import 'package:agendacliente/pages/criaagendamentoPage.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class Editaclientepage extends StatefulWidget {
  final Cliente cliente;
  const new({required this.cliente, super.key});

  @override
  State<Editaclientepage> createState() => _EditaclientepageState();
}

class _EditaclientepageState extends State<Editaclientepage> {
  TextEditingController namecontroller = TextEditingController();
  TextEditingController desccontroller = TextEditingController();

  late Cliente clienteEstado;

  List<Agendamento> listaAgendamento = [];
  List<Servico> listaServico = [];

  late List<DateTime> listaDias;

  Future<void> carrregarDados() async {
    List<Agendamento> agendamentoListaNovo =
        await Agendacontroller.listarAgendasPorCliente(widget.cliente.id);
    List<Servico> servicoLista = await Servicoscontroller.carregarServicos(
      null,
    );
    listaDias = agendamentoListaNovo
        .map((e) => DateTime(e.dia.year, e.dia.month, e.dia.day))
        .toSet()
        .toList();
    setState(() {
      listaAgendamento = agendamentoListaNovo;
      listaServico = servicoLista;
    });
  }

  @override
  void initState() {
    super.initState();
    carrregarDados();
    clienteEstado = widget.cliente;
  }

  @override
  void dispose() {
    namecontroller.dispose();
    desccontroller.dispose();
    super.dispose();
  }

  final formKey = GlobalKey<FormState>();

  void enviar() async {
    if (formKey.currentState!.validate()) {
      bool resultado = await Clientescontroller.editarCliente(
        widget.cliente.id,
        namecontroller.text,
        desccontroller.text,
      );

      if (resultado) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Salvo Com sucesso'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          clienteEstado.nome = (namecontroller.text.trim().isNotEmpty)
              ? namecontroller.text
              : clienteEstado.nome;
          clienteEstado.descricao = (desccontroller.text.trim().isNotEmpty)
              ? desccontroller.text
              : clienteEstado.descricao;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Algo de Errado, tente de novo'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<bool> enviar2(int id) async {
    int indice = listaAgendamento.indexWhere((item) => item.id == id);

    final bool? confirmado = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: (PrefsService.instance.cor == 1)
              ? Color.fromARGB(255, 36, 23, 76)
              : Colors.white,
          title: Text(
            'Deseja apagar?',
            style: TextStyle(
              color: (PrefsService.instance.cor == 1)
                  ? Colors.white
                  : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Realmente deseja apagar o serviço no dia ${DateFormat('dd/MM/yyyy').format((listaAgendamento[indice].dia))} ?',
            style: TextStyle(
              color: (PrefsService.instance.cor == 1)
                  ? Colors.white
                  : Colors.black,
              fontSize: 16,
            ),
          ),
          actions: <Widget>[
            TextButton(
              style: FilledButton.styleFrom(
                foregroundColor: Color.fromARGB(255, 0, 106, 245),
              ),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Não'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 0, 106, 245),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Sim'),
            ),
          ],
        );
      },
    );

    if (confirmado == true) {
      bool resultado = await Agendacontroller.apagarAgenda(id);

      if (resultado) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Apagado Com sucesso'),
            backgroundColor: Colors.green,
          ),
        );
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Algo de Errado, tente de novo'),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    Map<String, Color> cores = corAjuda.getMetod(PrefsService.instance.cor);
    return Scaffold(
      backgroundColor: cores['corDeFundoPrincipal'],
      body: Padding(
        padding: EdgeInsetsGeometry.all(10),
        child: ListView(
          children: [
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: cores['corDeFundo2'],
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nome do Cliente',
                    style: TextStyle(color: cores['corDeTexto'], fontSize: 17),
                  ),
                  SizedBox(height: 5),
                  Divider(),
                  SizedBox(height: 5),
                  Text(
                    widget.cliente.nome,
                    style: TextStyle(color: cores['corDeTexto'], fontSize: 17),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: cores['corDeFundo2'],
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Descrição do Cliente',
                    style: TextStyle(color: cores['corDeTexto'], fontSize: 17),
                  ),
                  SizedBox(height: 5),
                  Divider(),
                  SizedBox(height: 5),
                  Text(
                    (widget.cliente.descricao != null &&
                            widget.cliente.descricao!.trim().isNotEmpty)
                        ? widget.cliente.descricao!
                        : 'Sem Descrição',
                    style: TextStyle(color: cores['corDeTexto'], fontSize: 17),
                  ),
                ],
              ),
            ),
            SizedBox(height: 15),
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: cores['corDeFundo2'],
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.edit, color: cores['corDeTexto']),
                      SizedBox(width: 10),
                      Text(
                        'Editar',
                        style: TextStyle(
                          color: cores['corDeTexto'],
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 10),
                  Form(
                    key: formKey,
                    child: Column(
                      children: [
                        Textfieldajudante(
                          temaEscuro: (PrefsService.instance.cor == 1)
                              ? false
                              : true,
                          placeHolder: 'Novo Nome do Cliente (opcional)',
                          placeHolder2: '',
                          controller: namecontroller,
                        ),
                        SizedBox(height: 15),
                        Textfieldajudante(
                          temaEscuro: (PrefsService.instance.cor == 1)
                              ? false
                              : true,
                          placeHolder: 'Nova Descrição do Cliente (opcional)',
                          placeHolder2: '',
                          controller: desccontroller,
                        ),
                        SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cores['corDeBotao'],
                            foregroundColor: Colors.white,
                          ),
                          onPressed: enviar,
                          child: Text('Salvar alteração'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: cores['corDeFundo2'],
                borderRadius: BorderRadius.circular(5),
              ),
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          Criaagendamentopage(idUser: widget.cliente.id),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Agendar Um Serviço Para o Cliente',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: cores['corDeTexto'],
                          fontSize: 17,
                        ),
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(Icons.chevron_right, color: cores['corDeTexto']),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            if (listaAgendamento.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.only(top: 15, left: 15, right: 15),
                decoration: BoxDecoration(
                  color: cores['corDeFundo2'],
                  borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Agendamentos Com o Cliente',
                      style: TextStyle(
                        color: cores['corDeTexto'],
                        fontSize: 17,
                      ),
                    ),
                    SizedBox(height: 5),
                  ],
                ),
              ),
            ],
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: cores['corDeFundo2'],
                borderRadius: (listaAgendamento.isEmpty)
                    ? BorderRadius.circular(5)
                    : BorderRadius.vertical(bottom: Radius.circular(5)),
              ),
              child: (listaAgendamento.isEmpty)
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Agendamentos Com o Cliente',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),

                        Text(
                          'Nenhum Agendamento com o Cliente',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: listaDias.length,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: (BuildContext context, index) {
                        DateTime dia = listaDias[index];
                        List<Agendamento> listaPorDia = listaAgendamento
                            .where((element) => isSameDay(dia, element.dia))
                            .toList();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 5),
                            Row(
                              children: [
                                Icon(Icons.event, color: cores['corDeTexto']),
                                SizedBox(width: 10),
                                Text(
                                  DateFormat('dd/MM/yyyy').format(dia),
                                  style: TextStyle(
                                    color: cores['corDeTexto'],
                                    fontSize: 17,
                                  ),
                                ),
                              ],
                            ),
                            Divider(),
                            ListView.builder(
                              itemCount: listaPorDia.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (BuildContext context, index) {
                                Agendamento agendamento = listaPorDia[index];
                                final int indiceServico = listaServico
                                    .indexWhere(
                                      (item) =>
                                          item.id ==
                                          listaPorDia[index].servicoID,
                                    );
                                return Dismissible(
                                  key: ValueKey(agendamento.id),
                                  background: Container(
                                    color: Colors.red,
                                    alignment: Alignment.centerLeft,
                                    padding: EdgeInsets.only(left: 20),
                                    child: Icon(
                                      Icons.delete,
                                      color: Colors.white,
                                    ),
                                  ),
                                  child: GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              Agendadetalhadamente(
                                                agendamento: agendamento,
                                              ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      constraints: BoxConstraints(
                                        minHeight: 40,
                                      ),
                                      padding: EdgeInsets.all(5),
                                      margin: EdgeInsets.symmetric(vertical: 5),
                                      decoration: BoxDecoration(
                                        color: cores['corDeFundo4'],
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${DateFormat('HH:mm').format(agendamento.dia)} ${listaServico[indiceServico].nome} ${(agendamento.desconto != null) ? 'R\$${(listaServico[indiceServico].preco - agendamento.desconto!).toStringAsFixed(2)}' : 'R\$${listaServico[indiceServico].preco.toStringAsFixed(2)}'} ${widget.cliente.nome}',
                                              style: TextStyle(
                                                color: cores['corDeTexto'],
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              maxLines: 2,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  confirmDismiss: (direction) async {
                                    bool resultado = await enviar2(
                                      agendamento.id,
                                    );
                                    return resultado;
                                  },
                                  onDismissed: (direction) {
                                    setState(() {
                                      int idAgenda = listaPorDia[index].id;
                                      int indexGeral = listaAgendamento
                                          .indexWhere(
                                            (element) => element.id == idAgenda,
                                          );
                                      listaPorDia.removeAt(index);
                                      listaAgendamento.removeAt(indexGeral);
                                    });
                                  },
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      appBar: Appbargeral(titulo: 'Editar', leading: true),
    );
  }
}
/**Expanded(
                      child: ListView.builder(
                        itemCount: listaAgendamento.length,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (BuildContext context, index) {
                          final agendamento = listaAgendamento[index];
                          final int indiceServico = listaServico.indexWhere(
                            (item) =>
                                item.id == listaAgendamento[index].servicoID,
                          );
                          return Dismissible(
                            key: ValueKey(agendamento.id),
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerLeft,
                              padding: EdgeInsets.only(left: 20),
                              child: Icon(Icons.delete, color: Colors.white),
                            ),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => Agendadetalhadamente(
                                      agendamento: agendamento,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                width: double.infinity,
                                margin: EdgeInsets.all(5),
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: cores['corDeFundo2'],
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: listaCheckboxes[index],
                                      onChanged: (bool? novoValor) async {
                                        bool resultado =
                                            await Agendacontroller.marcadorDeConcluido(
                                              agendamento.id,
                                            );
                                        if (resultado) {
                                          setState(() {
                                            listaCheckboxes[index] =
                                                novoValor ?? false;
                                          });
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text('Algo Deu Errado'),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    Expanded(
                                      child: Text(
                                        '${DateFormat('HH:mm').format(agendamento.dia)} ${listaServico[indiceServico].nome} ${(agendamento.desconto != null) ? 'R\$${(listaServico[indiceServico].preco - agendamento.desconto!).toStringAsFixed(2)}' : 'R\$${listaServico[indiceServico].preco.toStringAsFixed(2)}'} ${widget.cliente.nome}',
                                        style: TextStyle(
                                          color: cores['corDeTexto'],
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        maxLines: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            confirmDismiss: (direction) async {
                              bool resultado = await enviar2(agendamento.id);
                              return resultado;
                            },
                            onDismissed: (direction) {
                              setState(() {
                                listaAgendamento.removeAt(index);
                              });
                            },
                          );
                        },
                      ),
                    ), */
