import 'package:agendacliente/ajudantes/appbargeral.dart';
import 'package:agendacliente/ajudantes/cores.dart';
import 'package:agendacliente/ajudantes/textfieldajudante.dart';
import 'package:agendacliente/controle/agendaController.dart';
import 'package:agendacliente/controle/clientesController.dart';
import 'package:agendacliente/controle/servicosController.dart';
import 'package:agendacliente/modelo/classes/clientes.dart';
import 'package:agendacliente/modelo/classes/servicos.dart';
import 'package:agendacliente/modelo/singleton.dart';
import 'package:agendacliente/pages/home.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

class Criaagendamentopage extends StatefulWidget {
  final DateTime? data;
  const new({this.data, super.key});

  @override
  State<Criaagendamentopage> createState() => _CriaagendamentopageState();
}

class _CriaagendamentopageState extends State<Criaagendamentopage> {
  TextEditingController descontoController = TextEditingController();
  TextEditingController dateController = TextEditingController();

  Future<void> selecionarData() async {
    DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      locale: Locale('pt', 'BR'),
      currentDate: widget.data,
    );

    if (dataEscolhida != null) {
      setState(() {
        dateController.text = DateFormat('dd/MM/yyyy').format(dataEscolhida);
      });
    }
  }

  final formKey = GlobalKey<FormState>();

  void enviar() async {
    if (dateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preencha a Data'), backgroundColor: Colors.red),
      );
      return;
    }
    if (listaClientes.isEmpty || listaServicos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não há Cliente ou Serviços Cadastrados!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (formKey.currentState!.validate()) {
      String dataIso = dateController.text.split('/').reversed.join('-');
      bool resultado = await Agendacontroller.salvarAgendamentos(
        DateTime.parse(dataIso),
        idCliente,
        idServico,
        double.tryParse(descontoController.text),
      );

      if (resultado) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Salvo Com sucesso'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Home()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Algo Deu Errado'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<Cliente> listaClientes = [];
  List<Servico> listaServicos = [];

  late int idCliente;
  late int idServico;

  bool carregando = true;

  Future<void> carregarDados() async {
    try {
      dateController.text = (widget.data != null)
          ? DateFormat('dd/MM/yyyy').format(widget.data!)
          : '';
      List<Cliente> listaClienteNovo =
          await Clientescontroller.carregarClientes(null);
      List<Servico> listaServicoNovo =
          await Servicoscontroller.carregarServicos(null);
      setState(() {
        listaClientes = listaClienteNovo;
        listaServicos = listaServicoNovo;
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
                    decoration: BoxDecoration(
                      color: cores['corDeFundo2'],
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Padding(
                      padding: EdgeInsetsGeometry.all(20),
                      child: Form(
                        key: formKey,
                        child: Column(
                          children: [
                            SizedBox(height: 20),

                            //Data===========================================================
                            TextFormField(
                              controller: dateController,
                              readOnly: true,
                              onTap: selecionarData,
                              decoration: InputDecoration(
                                labelText: 'Data Marcada',
                                hintText: 'DD/MM/AAAA',
                                suffixIcon: Icon(
                                  Icons.calendar_today,
                                  color: cores['corDeTexto'],
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                labelStyle: TextStyle(
                                  color: (PrefsService.instance.cor == 1)
                                      ? Colors.white
                                      : Colors.black,
                                  fontSize: 18,
                                ),
                                hintStyle: TextStyle(
                                  color: (PrefsService.instance.cor == 1)
                                      ? Colors.white
                                      : Colors.black,
                                  fontSize: 14,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide(color: Colors.indigo),
                                ),
                              ),
                              style: TextStyle(
                                color: (PrefsService.instance.cor == 1)
                                    ? Colors.white
                                    : Colors.black,
                                fontSize: 14,
                              ),
                            ),
                            //===========================================================

                            //Cliente===========================================================
                            SizedBox(height: 20),
                            if (listaClientes.isEmpty) ...[
                              TextFormField(
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Sem Cliente Cadastrado',
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color: (PrefsService.instance.cor == 1)
                                          ? Colors.white12
                                          : Colors.black12,
                                    ),
                                  ),
                                  labelStyle: TextStyle(
                                    color: (PrefsService.instance.cor == 1)
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ] else ...[
                              DropdownButtonFormField<String>(
                                decoration: InputDecoration(
                                  labelText: 'Escolha um Cliente',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  labelStyle: TextStyle(
                                    color: (PrefsService.instance.cor == 1)
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 18,
                                  ),
                                  hintStyle: TextStyle(
                                    color: (PrefsService.instance.cor == 1)
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 14,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color: Colors.indigo,
                                    ),
                                  ),
                                ),
                                dropdownColor: (PrefsService.instance.cor == 1)
                                    ? cores['corDeFundoPrincipal']
                                    : Colors.white,
                                style: TextStyle(
                                  color: (PrefsService.instance.cor == 1)
                                      ? Colors.white
                                      : Colors.black,
                                  fontSize: 14,
                                ),

                                isExpanded: true,
                                items: listaClientes.map((Cliente cliente) {
                                  return DropdownMenuItem<String>(
                                    value: '${cliente.id}',
                                    child: Text(cliente.nome),
                                  );
                                }).toList(),
                                onChanged: (String? novoValor) {
                                  setState(() {
                                    idCliente = int.parse(novoValor!);
                                  });
                                },
                                validator: (value) =>
                                    value == null ? 'Campo obrigatório' : null,
                              ),
                            ],

                            //===========================================================

                            //Serviço===========================================================
                            SizedBox(height: 20),
                            if (listaServicos.isEmpty) ...[
                              TextFormField(
                                enabled: false,
                                decoration: InputDecoration(
                                  labelText: 'Sem Serviço Cadastrado',
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color: (PrefsService.instance.cor == 1)
                                          ? Colors.white12
                                          : Colors.black12,
                                    ),
                                  ),
                                  labelStyle: TextStyle(
                                    color: (PrefsService.instance.cor == 1)
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ] else ...[
                              DropdownButtonFormField<String>(
                                decoration: InputDecoration(
                                  labelText: 'Escolha um Serviço',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  labelStyle: TextStyle(
                                    color: (PrefsService.instance.cor == 1)
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 18,
                                  ),
                                  hintStyle: TextStyle(
                                    color: (PrefsService.instance.cor == 1)
                                        ? Colors.white
                                        : Colors.black,
                                    fontSize: 14,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide(
                                      color: Colors.indigo,
                                    ),
                                  ),
                                ),
                                dropdownColor: (PrefsService.instance.cor == 1)
                                    ? cores['corDeFundoPrincipal']
                                    : Colors.white,
                                style: TextStyle(
                                  color: (PrefsService.instance.cor == 1)
                                      ? Colors.white
                                      : Colors.black,
                                  fontSize: 14,
                                ),

                                isExpanded: true,
                                items: listaServicos.map((Servico servico) {
                                  return DropdownMenuItem<String>(
                                    value: '${servico.id}',
                                    child: Text(
                                      "${servico.nome} R\$${servico.preco.toStringAsFixed(2)}",
                                    ),
                                  );
                                }).toList(),
                                onChanged: (String? novoValor) {
                                  setState(() {
                                    idServico = int.parse(novoValor!);
                                  });
                                },
                                validator: (value) =>
                                    value == null ? 'Campo obrigatório' : null,
                              ),
                            ],

                            //===========================================================

                            //Desconto===========================================================
                            SizedBox(height: 20),
                            Textfieldajudante(
                              temaEscuro: (PrefsService.instance.cor == 1)
                                  ? false
                                  : true,
                              placeHolder: 'Desconto (opcional)',
                              labelFlutante: true,
                              numerico: true,
                              placeHolder2: '',
                              controller: descontoController,
                            ),
                            SizedBox(height: 20),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cores['corDeBotao'],
                                foregroundColor: Colors.white,
                              ),
                              onPressed: enviar,
                              child: Text('Salvar Agendamento'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      appBar: Appbargeral(titulo: 'Novo Agendamento', leading: true),
    );
  }
}
