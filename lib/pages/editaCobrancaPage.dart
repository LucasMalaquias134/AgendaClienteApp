import 'package:agendacliente/ajudantes/appbargeral.dart';
import 'package:agendacliente/ajudantes/cores.dart';
import 'package:agendacliente/ajudantes/drawergeral.dart';
import 'package:agendacliente/ajudantes/textfieldajudante.dart';
import 'package:agendacliente/controle/cobrancaController.dart';
import 'package:agendacliente/modelo/classes/cobranca.dart';
import 'package:agendacliente/modelo/singleton.dart';
import 'package:agendacliente/pages/cobrancaPage.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Editacobrancapage extends StatefulWidget {
  final Cobranca cobranca;
  const new({required this.cobranca, super.key});

  @override
  State<Editacobrancapage> createState() => _EditacobrancapageState();
}

class _EditacobrancapageState extends State<Editacobrancapage> {
  TextEditingController parcelaPagasController = TextEditingController();

  bool isSwitched = false;
  int parcelasPagas = 0;

  bool carregando = true;

  Future<void> carregarDados() async {
    try {
      setState(() {
        isSwitched = widget.cobranca.automatico;
        parcelasPagas = widget.cobranca.parcelasPagas;
        widget.cobranca.diaSerPago.sort((a, b) => a.compareTo(b));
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

  bool jaPassou(DateTime dia) {
    return DateTime.now().isAfter(dia);
  }

  Future<bool> enviar() async {
    bool? confirmado = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: (PrefsService.instance.cor == 1)
              ? Color.fromARGB(255, 36, 23, 76)
              : Colors.white,
          title: Text(
            'Novo Valor',
            style: TextStyle(
              color: (PrefsService.instance.cor == 1)
                  ? Colors.white
                  : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Textfieldajudante(
            placeHolder: 'Novo valor',
            placeHolder2: '',
            temaEscuro: (PrefsService.instance.cor == 1) ? false : true,
            controller: parcelaPagasController,
            numerico: true,
            eIntOuDouble: false,
          ),
          actions: <Widget>[
            TextButton(
              style: FilledButton.styleFrom(
                foregroundColor: Color.fromARGB(255, 0, 106, 245),
              ),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 0, 106, 245),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Salvar'),
            ),
          ],
        );
      },
    );
    return confirmado ?? false;
  }

  Future<bool> enviar2() async {
    bool? confirmado = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: (PrefsService.instance.cor == 1)
              ? Color.fromARGB(255, 36, 23, 76)
              : Colors.white,
          title: Text(
            'Deseja mudar?',
            style: TextStyle(
              color: (PrefsService.instance.cor == 1)
                  ? Colors.white
                  : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Mesmo que mude os lucros já cadastrados não serão apagados.',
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
    return confirmado ?? false;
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nome da Cobrança',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        Text(
                          widget.cobranca.nome,
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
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
                          'Descrição da Cobrança',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        Text(
                          (widget.cobranca.descricao != null &&
                                  widget.cobranca.descricao!.trim().isNotEmpty)
                              ? widget.cobranca.descricao!
                              : "Sem descrição",
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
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
                          'Valor da Cobrança',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        Text(
                          'R\$${widget.cobranca.preco.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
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
                          'Quantidade De Parcelas',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        Text(
                          '${widget.cobranca.parcelas}',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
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
                          'Preço de Cada Parcela',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        Text(
                          'R\$${(widget.cobranca.preco / widget.cobranca.parcelas).toStringAsFixed(2)}',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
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
                          'Dia que foi criada',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        Text(
                          DateFormat('dd/MM/yyyy')
                              .format(widget.cobranca.diaFoiPedido),
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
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
                          'Dias de Pagar',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        ListView.builder(
                          itemCount: widget.cobranca.diaSerPago.length,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            if (jaPassou(widget.cobranca.diaSerPago[index])) {
                              if ((index + 1) <= parcelasPagas) {
                                return Container(
                                  padding: EdgeInsets.all(5),
                                  margin: EdgeInsets.symmetric(vertical: 5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.green),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        DateFormat('dd/MM/yyyy').format(
                                          widget.cobranca.diaSerPago[index],
                                        ),
                                        style: TextStyle(
                                          color: cores['corDeTexto'],
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Icon(Icons.check, color: Colors.green),
                                    ],
                                  ),
                                );
                              } else {
                                return Container(
                                  padding: EdgeInsets.all(5),
                                  margin: EdgeInsets.symmetric(vertical: 5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.red),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        DateFormat('dd/MM/yyyy').format(
                                          widget.cobranca.diaSerPago[index],
                                        ),
                                        style: TextStyle(
                                          color: cores['corDeTexto'],
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Icon(Icons.close, color: Colors.red),
                                    ],
                                  ),
                                );
                              }
                            } else {
                              if ((index + 1) <= parcelasPagas) {
                                return Container(
                                  padding: EdgeInsets.all(5),
                                  margin: EdgeInsets.symmetric(vertical: 5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.green),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        DateFormat('dd/MM/yyyy').format(
                                          widget.cobranca.diaSerPago[index],
                                        ),
                                        style: TextStyle(
                                          color: cores['corDeTexto'],
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Icon(Icons.check, color: Colors.green),
                                    ],
                                  ),
                                );
                              }
                            }
                            return Container(
                              padding: EdgeInsets.all(5),
                              margin: EdgeInsets.symmetric(vertical: 5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat(
                                      'dd/MM/yyyy',
                                    ).format(widget.cobranca.diaSerPago[index]),
                                    style: TextStyle(
                                      color: cores['corDeTexto'],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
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
                          'Número de Parcelas Pagas',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$parcelasPagas',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontSize: 17,
                              ),
                            ),
                            GestureDetector(
                              onTap: () async {
                                bool resultado = await enviar();
                                if (resultado) {
                                  if (parcelaPagasController.text
                                          .trim()
                                          .isNotEmpty &&
                                      int.parse(parcelaPagasController.text) <=
                                          widget.cobranca.parcelas) {
                                    bool resultado2 =
                                        await Cobrancacontroller.editarCobranca(
                                          widget.cobranca.id,
                                          int.parse(
                                            parcelaPagasController.text,
                                          ),
                                          null,
                                        );
                                    if (resultado2) {
                                      setState(() {
                                        parcelasPagas = int.parse(
                                          parcelaPagasController.text,
                                        );
                                      });
                                      bool resultado3 =
                                          await Cobrancacontroller.verificaSeExiste(
                                            widget.cobranca.id,
                                          );
                                      if (!resultado3) {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                Cobrancapage(),
                                          ),
                                        );
                                      }
                                    }
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Insira um valor válido'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: cores['corDeBotao'],
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                ),
                                width: 30,
                                height: 30,
                                child: Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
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
                          'Cadastramento de Lucro',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Divider(),
                        SizedBox(height: 5),
                        Row(
                          children: [
                            Switch(
                              value: isSwitched,
                              onChanged: (bool novoValor) async {
                                if (isSwitched) {
                                  bool resultado = await enviar2();
                                  if (resultado) {
                                    bool resultado2 =
                                        await Cobrancacontroller.editarCobranca(
                                          widget.cobranca.id,
                                          null,
                                          novoValor,
                                        );
                                    if (resultado2) {
                                      setState(() {
                                        isSwitched = novoValor;
                                      });
                                    }
                                  }
                                } else {
                                  bool resultado2 =
                                      await Cobrancacontroller.editarCobranca(
                                        widget.cobranca.id,
                                        null,
                                        novoValor,
                                      );
                                  if (resultado2) {
                                    setState(() {
                                      isSwitched = novoValor;
                                    });
                                    bool resultado3 =
                                        await Cobrancacontroller.verificaSeExiste(
                                          widget.cobranca.id,
                                        );
                                    if (!resultado3) {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => Cobrancapage(),
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                              activeThumbColor: Color.fromARGB(
                                255,
                                63,
                                81,
                                181,
                              ),
                            ),
                            Text(
                              isSwitched ? "Automático" : "Desligado",
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

      appBar: Appbargeral(titulo: 'Visualizar Cobrança', leading: true),
      drawer: Drawergeral(),
    );
  }
}
//DateFormat('dd/MM/yyyy').format(widget.cobranca.diaSerPago[index])
