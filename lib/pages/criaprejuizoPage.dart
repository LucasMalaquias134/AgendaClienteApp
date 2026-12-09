import 'package:agendacliente/ajudantes/appbargeral.dart';
import 'package:agendacliente/ajudantes/cores.dart';
import 'package:agendacliente/ajudantes/textfieldajudante.dart';
import 'package:agendacliente/controle/prejuizoController.dart';
import 'package:agendacliente/modelo/singleton.dart';
import 'package:agendacliente/pages/home.dart';
import 'package:agendacliente/pages/saldoPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

class Criaprejuizopage extends StatefulWidget {
  final DateTime? sugestao;
  final bool homeOrPreju;
  const new({this.sugestao, required this.homeOrPreju, super.key});

  @override
  State<Criaprejuizopage> createState() => _CriaprejuizopageState();
}

class _CriaprejuizopageState extends State<Criaprejuizopage> {
  TextEditingController dateController = TextEditingController();
  TextEditingController nomeController = TextEditingController();
  TextEditingController descController = TextEditingController();
  TextEditingController precoController = TextEditingController();

  late DateTime dataParaEnviar;

  Future<void> selecionarData() async {
    DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      locale: Locale('pt', 'BR'),
      currentDate: DateTime.now(),
    );

    if (dataEscolhida == null) return;

    setState(() {
      dateController.text = DateFormat('dd/MM/yyyy').format(dataEscolhida);
      dataParaEnviar = DateTime(
        dataEscolhida.year,
        dataEscolhida.month,
        dataEscolhida.day,
        dataParaEnviar.hour,
        dataParaEnviar.minute,
      );
    });
  }

  bool carregando = true;

  Future<void> carregarDados() async {
    try {
      setState(() {
        dataParaEnviar = widget.sugestao ?? DateTime.now();
        dateController.text = (widget.sugestao != null)
            ? DateFormat('dd/MM/yyyy').format(widget.sugestao!)
            : DateFormat('dd/MM/yyyy').format(DateTime.now());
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
  void dispose() {
    dateController.dispose();
    nomeController.dispose();
    descController.dispose();
    precoController.dispose();
    super.dispose();
  }

  final formKey = GlobalKey<FormState>();

  void enviar() async {
    if (dateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preencha a Data'), backgroundColor: Colors.red),
      );
      return;
    }

    if (formKey.currentState!.validate()) {
      bool resultado = await Prejuizocontroller.salvarPrejuizo(
        dataParaEnviar,
        nomeController.text,
        descController.text,
        double.parse(precoController.text),
      );

      if (resultado) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Salvo Com sucesso'),
            backgroundColor: Colors.green,
          ),
        );
        if (widget.homeOrPreju) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => Home(diaSugestao: dataParaEnviar),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => Saldopage(selecionadoSugestao: 2),
            ),
          );
        }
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
                    width: double.infinity,
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: cores['corDeFundo2'],
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    child: Form(
                      key: formKey,
                      child: Column(
                        children: [
                          //Data===========================================================
                          SizedBox(height: 20),
                          TextFormField(
                            controller: dateController,
                            readOnly: true,
                            onTap: selecionarData,
                            decoration: InputDecoration(
                              labelText: 'Selecione a Data',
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
                          //Nome===========================================================
                          SizedBox(height: 20),
                          Textfieldajudante(
                            placeHolder: 'Nome',
                            controller: nomeController,
                            temaEscuro: (PrefsService.instance.cor == 1)
                                ? false
                                : true,
                            placeHolder2: '',
                            validador: (p0) {
                              if (p0 == null || p0.trim().isEmpty) {
                                return 'Preencha esse campo!';
                              }
                              return null;
                            },
                          ),

                          //Descricao===========================================================
                          SizedBox(height: 20),
                          Textfieldajudante(
                            placeHolder: 'Descrição (opcional)',
                            controller: descController,
                            temaEscuro: (PrefsService.instance.cor == 1)
                                ? false
                                : true,
                            placeHolder2: '',
                          ),
                          //Preco===========================================================
                          SizedBox(height: 20),
                          Textfieldajudante(
                            placeHolder: 'Valor',
                            controller: precoController,
                            temaEscuro: (PrefsService.instance.cor == 1)
                                ? false
                                : true,
                            placeHolder2: '',
                            numerico: true,
                            validador: (p0) {
                              if (p0 == null || p0.trim().isEmpty) {
                                return 'Preencha esse campo!';
                              }
                              return null;
                            },
                          ),

                          //Enviar===========================================================
                          SizedBox(height: 20),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: cores['corDeBotao'],
                              foregroundColor: Colors.white,
                            ),
                            onPressed: enviar,
                            child: Text('Cadastrar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
      appBar: Appbargeral(titulo: 'Cadastrar Prejuízo', leading: true),
    );
  }
}
