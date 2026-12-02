import 'package:agendacliente/ajudantes/appbargeral.dart';
import 'package:agendacliente/ajudantes/cores.dart';
import 'package:agendacliente/controle/clientesController.dart';
import 'package:agendacliente/controle/servicosController.dart';
import 'package:agendacliente/modelo/classes/agendamento.dart';
import 'package:agendacliente/modelo/classes/clientes.dart';
import 'package:agendacliente/modelo/classes/servicos.dart';
import 'package:agendacliente/modelo/singleton.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Agendadetalhadamente extends StatefulWidget {
  final Agendamento agendamento;
  const new({required this.agendamento, super.key});

  @override
  State<Agendadetalhadamente> createState() => _AgendadetalhadamenteState();
}

class _AgendadetalhadamenteState extends State<Agendadetalhadamente> {
  bool carregando = true;

  List<Cliente> listaClientes = [];
  List<Servico> listaServico = [];

  late int indiceCliente;
  late int indiceServico;

  Future<void> carregarDados() async {
    try {
      List<Cliente> clienteLista = await Clientescontroller.carregarClientes(
        null,
      );
      List<Servico> servicoLista = await Servicoscontroller.carregarServicos(
        null,
      );
      int indiceClienteInitState = clienteLista.indexWhere(
        (item) => item.id == widget.agendamento.clienteID,
      );
      int indiceServicoInitState = servicoLista.indexWhere(
        (item) => item.id == widget.agendamento.servicoID,
      );
      setState(() {
        listaServico = servicoLista;
        listaClientes = clienteLista;
        indiceCliente = indiceClienteInitState;
        indiceServico = indiceServicoInitState;
        carregando = false;
      });
    } catch (e) {
      print("Sem dados persistidos ( metodo carregar dados ) $e");
    }
  }

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  @override
  Widget build(BuildContext context) {
    Map<String, Color> cores = corAjuda.getMetod(PrefsService.instance.cor);
    return Scaffold(
      backgroundColor: cores['corDeFundoPrincipal'],
      body: carregando
          ? Center(
              child: Padding(
                padding: EdgeInsetsGeometry.all(50),
                child: LinearProgressIndicator(
                  color: cores['corDeBotao'],
                  backgroundColor: Colors.transparent,
                ),
              ),
            )
          : Padding(
              padding: EdgeInsetsGeometry.all(10),
              child: ListView(
                children: [
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: cores['corDeFundo2'],
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Dia',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                        Spacer(),
                        Text(
                          DateFormat('dd/MM/yyyy')
                              .format((widget.agendamento.dia)),
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nome do Cliente',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        Text(
                          listaClientes[indiceCliente].nome,
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nome do Serviço',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        Text(
                          listaServico[indiceServico].nome,
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Preço do Serviço',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                        Spacer(),
                        Text(
                          'R\$${listaServico[indiceServico].preco.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Desconto',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                        Spacer(),
                        Text(
                          (widget.agendamento.desconto != null)
                              ? 'R\$${widget.agendamento.desconto!.toStringAsFixed(2)}'
                              : 'Sem Desconto',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Saldo',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                        Spacer(),
                        Text(
                          (widget.agendamento.desconto != null)
                              ? 'R\$${(listaServico[indiceServico].preco - widget.agendamento.desconto!).toStringAsFixed(2)}'
                              : 'R\$${listaServico[indiceServico].preco.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                ],
              ),
            ),
      appBar: Appbargeral(titulo: 'Agendamento', leading: true),
    );
  }
}
