import 'package:agendacliente/ajudantes/appbargeral.dart';
import 'package:agendacliente/ajudantes/cores.dart';
import 'package:agendacliente/ajudantes/drawergeral.dart';
import 'package:agendacliente/ajudantes/textfieldajudante.dart';
import 'package:agendacliente/controle/cobrancaController.dart';
import 'package:agendacliente/modelo/classes/cobranca.dart';
import 'package:agendacliente/modelo/singleton.dart';
import 'package:agendacliente/pages/calendarioParaCobrancaPage.dart';
import 'package:agendacliente/pages/editaCobrancaPage.dart';
import 'package:agendacliente/pages/home.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Cobrancapage extends StatefulWidget {
  final DateTime? diaSugestao;
  const new({this.diaSugestao, super.key});

  @override
  State<Cobrancapage> createState() => _CobrancapageState();
}

class _CobrancapageState extends State<Cobrancapage> {
  TextEditingController agendaTextController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController nomeController = TextEditingController();
  TextEditingController descController = TextEditingController();
  TextEditingController precoController = TextEditingController();
  TextEditingController parcelaController = TextEditingController();
  TextEditingController parcelaPagaController = TextEditingController();

  int? idAgenda;

  bool isSwitched = false;

  double? preco;
  double? razaoDePrecoPorParcela;
  int? quantidadeDeDiasParaPagar;

  Map<int, DateTime> listaDeDaTeTimeDiasParaPagar = {};
  List<TextEditingController> listaDeTextEditParaPagar = [];

  Future<String> selecionarDataPorCada(int index) async {
    DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      locale: Locale('pt', 'BR'),
      currentDate: DateTime.now(),
    );

    if (dataEscolhida == null) {
      if (listaDeDaTeTimeDiasParaPagar.containsKey(index)) {
        listaDeDaTeTimeDiasParaPagar.remove(index);
      }
      return '';
    }
    //DateTime(dataEscolhida.year, dataEscolhida.month, dataEscolhida.day)
    setState(() {
      listaDeDaTeTimeDiasParaPagar[index] = DateTime(
        dataEscolhida.year,
        dataEscolhida.month,
        dataEscolhida.day,
      );
    });
    return DateFormat('dd/MM/yyyy').format(dataEscolhida);
  }

  DateTime? dataParaEnviar;

  Future<void> selecionarData() async {
    DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      locale: Locale('pt', 'BR'),
      currentDate: dataParaEnviar,
    );

    if (dataEscolhida == null) return;

    setState(() {
      dateController.text = DateFormat('dd/MM/yyyy').format(dataEscolhida);
      dataParaEnviar = DateTime(
        dataEscolhida.year,
        dataEscolhida.month,
        dataEscolhida.day,
      );
    });
  }

  final formKey = GlobalKey<FormState>();

  void enviar() async {
    if (idAgenda == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selecione uma Agenda!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (dataParaEnviar == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Preencha o dia que foi realizado!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (listaDeDaTeTimeDiasParaPagar.isEmpty ||
        listaDeDaTeTimeDiasParaPagar.length != quantidadeDeDiasParaPagar) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Preencha os dias de pagamento!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (formKey.currentState!.validate()) {
      bool resultado = await Cobrancacontroller.criarCobrancas(
        idAgenda!,
        listaDeDaTeTimeDiasParaPagar.entries.map((e) {
          return e.value;
        }).toList(),
        dataParaEnviar!,
        quantidadeDeDiasParaPagar!,
        (parcelaPagaController.text.trim().isNotEmpty)
            ? int.parse(parcelaPagaController.text)
            : 0,
        double.parse(precoController.text),
        nomeController.text,
        descController.text,
        isSwitched,
      );

      if (resultado) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Salvo Com sucesso'),
            backgroundColor: Colors.green,
          ),
        );
        if (widget.diaSugestao != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Home()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Cobrancapage()),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Algo Deu Errado, verifique se há parcelas com o mesmo dia',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  bool carregando = true;
  int selecionado = 0;
  bool umaVez = true;
  bool listagemOrdemNormal = true;

  TextEditingController pesquisaController = TextEditingController();

  Map<int, String> listaDeLimite = {
    0: 'Não Ordernar',
    1: 'Maior Preço',
    2: 'Menor Preço',
    3: 'Maior Número de Parcela',
    4: 'Menor Número de Parcela',
    5: 'Maior número de Parcelas Pagas',
    6: 'Menor número de Parcelas Pagas',
    7: 'Parcelados',
    8: 'Não Parcelados',
  };
  int valorLimite = 0;

  List<Cobranca> listaCobrancas = [];

  Future<void> carregarDados() async {
    try {
      List<Cobranca> listaCobrancasNovas =
          await Cobrancacontroller.carregarCobrancas('', valorLimite);
      setState(() {
        if (widget.diaSugestao != null && umaVez) {
          umaVez = false;
          selecionado = 1;
          dataParaEnviar = widget.diaSugestao;
          dateController.text = DateFormat('dd/MM/yyyy')
              .format(widget.diaSugestao!);
        }
        listaCobrancas = listaCobrancasNovas;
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

  Future<void> selecionarAgenda() async {
    (int valor, String texto, DateTime dia)? resultadoId = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => Calendarioparacobrancapage()),
    );
    setState(() {
      if (resultadoId != null) {
        idAgenda = resultadoId.$1;
        agendaTextController.text = resultadoId.$2;
        dateController.text = DateFormat('dd/MM/yyyy').format(resultadoId.$3);
        dataParaEnviar = resultadoId.$3;
      }
    });
  }

  Future<bool> enviar3(int id) async {
    int indice = listaCobrancas.indexWhere((item) => item.id == id);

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
            'Realmente deseja apagar a cobrança ${listaCobrancas[indice].nome} do dia ${DateFormat('dd/MM/yyyy').format(listaCobrancas[indice].diaFoiPedido)} ?',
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
      bool resultado = await Cobrancacontroller.apagarCobranca(id);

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
                  //Ver=============================================================================
                  if (selecionado == 0) ...[
                    Textfieldajudante(
                      temaEscuro: (PrefsService.instance.cor == 1)
                          ? false
                          : true,
                      placeHolder: 'Pesquisar',
                      placeHolder2: '',
                      controller: pesquisaController,
                      enviado: (p0) async {
                        List<Cobranca> listaCobrancasNovas =
                            await Cobrancacontroller.carregarCobrancas(
                              pesquisaController.text,
                              valorLimite,
                            );
                        setState(() {
                          listaCobrancas = listaCobrancasNovas;
                        });
                      },
                    ),
                    SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: 'Ordernar',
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
                      initialValue: '$valorLimite',
                      items: listaDeLimite.entries.map((entry) {
                        return DropdownMenuItem<String>(
                          value: '${entry.key}',
                          child: Text(entry.value),
                        );
                      }).toList(),
                      onChanged: (String? novoValor) async {
                        List<Cobranca> listaCobrancasNovas =
                            await Cobrancacontroller.carregarCobrancas(
                              pesquisaController.text,
                              int.parse(novoValor!),
                            );
                        setState(() {
                          listaCobrancas = listaCobrancasNovas;
                          valorLimite = int.parse(novoValor);
                        });
                      },
                      validator: (value) =>
                          value == null ? 'Campo obrigatório' : null,
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cores['corDeFundo2'],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (listaCobrancas.isEmpty) ...[
                            Text(
                              'Listagem De Cobranças',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Divider(),
                            SizedBox(height: 5),
                            Text(
                              'Não há nenhuma Cobrança Cadastrada Ainda!',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ] else ...[
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  listaCobrancas = listaCobrancas.reversed
                                      .toList();
                                  listagemOrdemNormal = !listagemOrdemNormal;
                                });
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Listagem De Cobranças',
                                      style: TextStyle(
                                        color: cores['corDeTexto'],
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.start,
                                    ),
                                  ),
                                  SizedBox(width: 2),
                                  Icon(
                                    (listagemOrdemNormal)
                                        ? Icons.arrow_drop_down
                                        : Icons.arrow_drop_up,
                                    color: cores['corDeBotao'],
                                    size: 30,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 5),
                            ListView.builder(
                              itemCount: listaCobrancas.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (BuildContext context, index) {
                                Cobranca cobranca = listaCobrancas[index];
                                return Dismissible(
                                  key: ValueKey(cobranca.id),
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
                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              Editacobrancapage(
                                                cobranca: cobranca,
                                              ),
                                        ),
                                      );
                                      List<Cobranca> listaCobrancasNovas =
                                          await Cobrancacontroller.carregarCobrancas(
                                            pesquisaController.text,
                                            valorLimite,
                                          );
                                      setState(() {
                                        listaCobrancas = listaCobrancasNovas;
                                      });
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      constraints: BoxConstraints(
                                        minHeight: 40,
                                      ),
                                      padding: EdgeInsets.all(10),
                                      margin: EdgeInsets.symmetric(vertical: 5),
                                      decoration: BoxDecoration(
                                        color: cores['corDeFundo4'],
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${cobranca.nome} ${DateFormat('dd/MM/yyyy').format(cobranca.diaFoiPedido)} R\$${cobranca.preco.toStringAsFixed(2)} / ${cobranca.parcelas}',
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
                                    bool resultado = await enviar3(cobranca.id);
                                    return resultado;
                                  },
                                  onDismissed: (direction) async {
                                    setState(() {
                                      listaCobrancas.removeAt(index);
                                    });
                                  },
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cores['corDeFundo2'],
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            //AgendaID=========================================================================================================
                            SizedBox(height: 5),
                            TextFormField(
                              controller: agendaTextController,
                              readOnly: true,
                              onTap: selecionarAgenda,
                              decoration: InputDecoration(
                                labelText: 'Selecionar Agenda',
                                hintText: '',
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
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Preencha esse campo!';
                                }
                                return null;
                              },
                            ),
                            //DiaQueFoiRealizado=========================================================================================================
                            SizedBox(height: 15),
                            TextFormField(
                              controller: dateController,
                              readOnly: true,
                              onTap: selecionarData,
                              decoration: InputDecoration(
                                labelText: 'Dia que foi realizado',
                                hintText: '',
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
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Preencha esse campo!';
                                }
                                return null;
                              },
                            ),
                            //Nome=========================================================================================================
                            SizedBox(height: 15),
                            Textfieldajudante(
                              placeHolder: 'Nome',
                              placeHolder2: '',
                              controller: nomeController,
                              temaEscuro: (PrefsService.instance.cor == 1)
                                  ? false
                                  : true,
                              validador: (p0) {
                                if (p0 == null || p0.trim().isEmpty) {
                                  return 'Preencha esse campo!';
                                }
                                return null;
                              },
                            ),
                            //Descrição=========================================================================================================
                            SizedBox(height: 15),
                            Textfieldajudante(
                              placeHolder: 'Descrição(Opcional)',
                              placeHolder2: '',
                              controller: descController,
                              temaEscuro: (PrefsService.instance.cor == 1)
                                  ? false
                                  : true,
                            ),
                            //=========================================================================================================
                            SizedBox(height: 15),
                            Row(
                              children: [
                                //preco=========================================================================================================
                                Expanded(
                                  child: Textfieldajudante(
                                    placeHolder: 'Preço Total',
                                    placeHolder2: '',
                                    controller: precoController,
                                    numerico: true,
                                    temaEscuro: (PrefsService.instance.cor == 1)
                                        ? false
                                        : true,
                                    validador: (p0) {
                                      if (p0 == null || p0.trim().isEmpty) {
                                        return 'Preencha esse campo!';
                                      }
                                      return null;
                                    },
                                    enviado: (p0) {
                                      if (p0 != null && p0.trim().isNotEmpty) {
                                        setState(() {
                                          preco = double.parse(p0);
                                          razaoDePrecoPorParcela =
                                              (quantidadeDeDiasParaPagar !=
                                                  null)
                                              ? double.parse(p0) /
                                                    quantidadeDeDiasParaPagar!
                                                        .toDouble()
                                              : null;
                                        });
                                      }
                                    },
                                  ),
                                ),
                                //Parcela=========================================================================================================
                                SizedBox(width: 15),
                                Expanded(
                                  child: Textfieldajudante(
                                    placeHolder: 'Parcelas',
                                    placeHolder2: '',
                                    controller: parcelaController,
                                    numerico: true,
                                    eIntOuDouble: false,
                                    temaEscuro: (PrefsService.instance.cor == 1)
                                        ? false
                                        : true,
                                    validador: (p0) {
                                      if (p0 == null || p0.trim().isEmpty) {
                                        return 'Preencha esse campo!';
                                      }
                                      if (int.parse(p0) > 18) {
                                        return 'O número de parcelas não pode ser maior que 18!';
                                      }
                                      if (int.parse(p0) <= 0) {
                                        return 'Número Inválido!';
                                      }
                                      return null;
                                    },
                                    enviado: (p0) {
                                      if (p0 != null && p0.trim().isNotEmpty) {
                                        listaDeTextEditParaPagar.clear();
                                        listaDeDaTeTimeDiasParaPagar.clear();
                                        if (int.parse(p0) <= 18) {
                                          for (
                                            var i = 0;
                                            i < int.parse(p0);
                                            i++
                                          ) {
                                            listaDeTextEditParaPagar.add(
                                              TextEditingController(),
                                            );
                                          }
                                        }
                                        setState(() {
                                          quantidadeDeDiasParaPagar = int.parse(
                                            p0,
                                          );
                                          razaoDePrecoPorParcela =
                                              (preco != null)
                                              ? preco! / double.parse(p0)
                                              : null;
                                        });
                                      } else if (p0 != null &&
                                          p0.trim().isEmpty) {
                                        setState(() {
                                          quantidadeDeDiasParaPagar = null;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            //Razao=========================================================================================================
                            if (razaoDePrecoPorParcela != null) ...[
                              Text(
                                'Razão do Preço por Parcela ${razaoDePrecoPorParcela?.toStringAsFixed(2)}',
                                style: TextStyle(color: cores['corDeTexto']),
                              ),
                            ],
                            //ParcelasPagas=========================================================================================================
                            SizedBox(height: 15),
                            Textfieldajudante(
                              placeHolder: 'Parcelas Pagas(Opcional)',
                              placeHolder2: '',
                              controller: parcelaPagaController,
                              numerico: true,
                              eIntOuDouble: false,
                              temaEscuro: (PrefsService.instance.cor == 1)
                                  ? false
                                  : true,
                              validador: (p0) {
                                if (p0 != null &&
                                    p0.trim().isNotEmpty &&
                                    (quantidadeDeDiasParaPagar != null &&
                                            int.parse(p0) >
                                                quantidadeDeDiasParaPagar! ||
                                        int.parse(p0) > 18)) {
                                  return 'Número inválido de parcelas Pagas!';
                                }
                                return null;
                              },
                            ),
                            //DiasParaPagar=========================================================================================================
                            SizedBox(height: 15),
                            Text(
                              'Quantidade De Dias para Pagar',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                              ),
                            ),
                            SizedBox(height: 5),
                            if (quantidadeDeDiasParaPagar != null &&
                                quantidadeDeDiasParaPagar! <= 18) ...[
                              ListView.builder(
                                itemCount: quantidadeDeDiasParaPagar,
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemBuilder: (BuildContext context, index) {
                                  return Container(
                                    width: double.infinity,
                                    margin: EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: cores['corDeFundo2'],
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: TextFormField(
                                      controller:
                                          listaDeTextEditParaPagar[index],
                                      readOnly: true,
                                      onTap: () async {
                                        String string =
                                            await selecionarDataPorCada(index);
                                        setState(() {
                                          listaDeTextEditParaPagar[index].text =
                                              string;
                                        });
                                      },
                                      decoration: InputDecoration(
                                        labelText:
                                            'Dia de Pagamento ${index + 1}',
                                        hintText: '',
                                        suffixIcon: Icon(
                                          Icons.calendar_today,
                                          color: cores['corDeTexto'],
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                        ),
                                        labelStyle: TextStyle(
                                          color:
                                              (PrefsService.instance.cor == 1)
                                              ? Colors.white
                                              : Colors.black,
                                          fontSize: 18,
                                        ),
                                        hintStyle: TextStyle(
                                          color:
                                              (PrefsService.instance.cor == 1)
                                              ? Colors.white
                                              : Colors.black,
                                          fontSize: 14,
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            15,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.indigo,
                                          ),
                                        ),
                                      ),
                                      style: TextStyle(
                                        color: (PrefsService.instance.cor == 1)
                                            ? Colors.white
                                            : Colors.black,
                                        fontSize: 14,
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Preencha esse campo!';
                                        }
                                        return null;
                                      },
                                    ),
                                  );
                                },
                              ),
                            ] else if (quantidadeDeDiasParaPagar != null &&
                                quantidadeDeDiasParaPagar! > 18) ...[
                              Text(
                                'O numero de parcelas não pode ser maior que 18!',
                                style: TextStyle(color: cores['corDeTexto']),
                                textAlign: TextAlign.start,
                              ),
                            ] else ...[
                              Text(
                                'Insira o número de Parcelas',
                                style: TextStyle(color: cores['corDeTexto']),
                                textAlign: TextAlign.start,
                              ),
                            ],
                            //automatico=========================================================================================================
                            Row(
                              children: [
                                Switch(
                                  value: isSwitched,
                                  onChanged: (bool novoValor) async {
                                    setState(() {
                                      isSwitched = novoValor;
                                    });
                                  },
                                  activeThumbColor: Color.fromARGB(
                                    255,
                                    63,
                                    81,
                                    181,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    "Cobrança Automática",
                                    style: TextStyle(
                                      color: cores['corDeTexto'],
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    ' a Partir do Vencimento de Cada Dia de Pagamento o preço da parcela é Transformada em Lucro no Dia',
                                    style: TextStyle(
                                      color: cores['corDeTexto'],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            //Botao=========================================================================================================
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: cores['corDeBotao'],
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: enviar,
                                  child: Text('Salvar Cobrança'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        onTap: (int index) {
          setState(() {
            carregando = true;
            selecionado = index;
          });
          carregarDados();
        },
        currentIndex: selecionado,
        backgroundColor: cores['corDeFundo2'],
        selectedItemColor: cores['corDeBotao'],
        unselectedItemColor: cores['corDeTexto'],
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.remove_red_eye),
            label: 'Ver Cobranças',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Criar Cobrança',
          ),
        ],
      ),
      appBar: Appbargeral(titulo: 'Cobranças'),
      drawer: Drawergeral(),
    );
  }
}
