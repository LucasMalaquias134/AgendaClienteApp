import 'dart:math';

import 'package:agendacliente/ajudantes/appbargeral.dart';
import 'package:agendacliente/ajudantes/cores.dart';
import 'package:agendacliente/ajudantes/drawergeral.dart';
import 'package:agendacliente/controle/graficoController.dart';
import 'package:agendacliente/controle/lucroController.dart';
import 'package:agendacliente/controle/prejuizoController.dart';
import 'package:agendacliente/controle/saldoController.dart';
import 'package:agendacliente/modelo/classes/lucro.dart';
import 'package:agendacliente/modelo/classes/prejuizo.dart';
import 'package:agendacliente/modelo/classes/saldo.dart';
import 'package:agendacliente/modelo/singleton.dart';
import 'package:agendacliente/pages/crialucroPage.dart';
import 'package:agendacliente/pages/criaprejuizoPage.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class Saldopage extends StatefulWidget {
  final int? selecionadoSugestao;
  const new({this.selecionadoSugestao, super.key});

  @override
  State<Saldopage> createState() => _SaldopageState();
}

class _SaldopageState extends State<Saldopage> {
  int selecionado = 0;
  bool umaVez = true;
  bool floatingButton = false;

  Map<int, String> listaDeOpcao = {0: 'Saldo', 1: 'Lucros', 2: 'Prejuízos'};
  Map<int, String> listaDeLimite = {
    0: 'Essa Semana',
    1: 'Semana Passada',
    2: 'Esse mês',
    3: 'Mês passado',
    4: 'Ultimos 3 meses',
    5: 'Ultimos 4 meses',
    6: 'Ultimos 5 meses',
    7: 'Ultimo 6 meses',
    8: 'Esse ano',
    9: 'Tudo',
  };
  int valorLimite = 0;

  List<String> dias = [];
  List<FlSpot> listaFlSpots = [];

  double obterMenorY(List<FlSpot> spots) {
    if (spots.isEmpty) return 0.0;
    return spots.map((spot) => spot.y).reduce(min);
  }

  double obterMaiorY(List<FlSpot> spots) {
    if (spots.isEmpty) return 0.0;
    return spots.map((spot) => spot.y).reduce(max);
  }

  late List<dynamic> lista;
  List<dynamic> listaNova = [];

  late List<DateTime> listaDias;

  bool carregando = true;

  bool listagemOrdemNormal = true;

  Future<void> carregarDados() async {
    try {
      if (umaVez) {
        selecionado = widget.selecionadoSugestao ?? 0;
        umaVez = false;
      }
      switch (selecionado) {
        case 0:
          listaNova = await Saldocontroller.carregarSaldos();
          listaDias = listaNova
              .map((e) => DateTime(e.dia.year, e.dia.month, e.dia.day))
              .toSet()
              .toList();
          setState(() {
            floatingButton = false;
          });
          break;
        case 1:
          listaNova = await Lucrocontroller.carregarLucros();
          listaDias = listaNova
              .map((e) => DateTime(e.dia.year, e.dia.month, e.dia.day))
              .toSet()
              .toList();
          setState(() {
            floatingButton = true;
          });
          break;
        case 2:
          listaNova = await Prejuizocontroller.carregarPrejuizos();
          listaDias = listaNova
              .map((e) => DateTime(e.dia.year, e.dia.month, e.dia.day))
              .toSet()
              .toList();
          setState(() {
            floatingButton = true;
          });
          break;
      }

      List<String> diasNovos = await Graficocontroller.listaDias(
        valorLimite,
        selecionado,
      );

      List<FlSpot> listaFlSpotsNovos = await Graficocontroller.listaValores(
        valorLimite,
        selecionado,
      );

      setState(() {
        listagemOrdemNormal = true;
        listaFlSpots = listaFlSpotsNovos;
        dias = diasNovos;
        lista = listaNova;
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

  Future<bool> enviar2(int id, bool lucroOrPreju) async {
    int indice = lista.indexWhere((item) => item.id == id);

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
            'Realmente deseja apagar o ${(lucroOrPreju) ? 'lucro' : 'prejuízo'} do dia ${DateFormat('dd/MM/yyyy').format((lista[indice].dia))} ?',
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
      bool resultado = false;
      if (lucroOrPreju) {
        resultado = await Lucrocontroller.apagarLucro(id);
      } else {
        resultado = await Prejuizocontroller.apagarPrejuizo(id);
      }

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

  Future<void> verDetalhadoLucro(int id, bool lucroOrPreju) {
    dynamic dinamico = 0;
    if (lucroOrPreju) {
      dinamico = lista.cast<Lucro>().firstWhere((element) => element.id == id);
    } else {
      dinamico = lista.cast<Prejuizo>().firstWhere(
        (element) => element.id == id,
      );
    }
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: (PrefsService.instance.cor == 1)
              ? Color.fromARGB(255, 36, 23, 76)
              : Colors.white,
          title: Text(
            'Detalhes',
            style: TextStyle(
              color: (PrefsService.instance.cor == 1)
                  ? Colors.white
                  : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nome',
                  style: TextStyle(
                    color: (PrefsService.instance.cor == 1)
                        ? Colors.white
                        : Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Divider(),
                Text(
                  dinamico.nome,
                  style: TextStyle(
                    color: (PrefsService.instance.cor == 1)
                        ? Colors.white
                        : Colors.black,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 20),

                Text(
                  'Preço',
                  style: TextStyle(
                    color: (PrefsService.instance.cor == 1)
                        ? Colors.white
                        : Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Divider(),
                Text(
                  'R\$${dinamico.preco.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: (PrefsService.instance.cor == 1)
                        ? Colors.white
                        : Colors.black,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 20),

                Text(
                  'Descrição',
                  style: TextStyle(
                    color: (PrefsService.instance.cor == 1)
                        ? Colors.white
                        : Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Divider(),
                Text(
                  (dinamico.descricao != null &&
                          dinamico.descricao!.trim().isNotEmpty)
                      ? dinamico.descricao!
                      : 'Sem Descrição',
                  style: TextStyle(
                    color: (PrefsService.instance.cor == 1)
                        ? Colors.white
                        : Colors.black,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
          actions: <Widget>[
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 0, 106, 245),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('OK'),
            ),
          ],
        );
      },
    );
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
              padding: EdgeInsets.all(10),
              child: ListView(
                children: [
                  SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Escolha um Limite',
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
                      List<String> diasNovos =
                          await Graficocontroller.listaDias(
                            int.parse(novoValor!),
                            selecionado,
                          );
                      List<FlSpot> listaFlSpotsNovos =
                          await Graficocontroller.listaValores(
                            int.parse(novoValor),
                            selecionado,
                          );
                      setState(() {
                        listaFlSpots = listaFlSpotsNovos;
                        dias = diasNovos;
                        valorLimite = int.parse(novoValor);
                      });
                    },
                    validator: (value) =>
                        value == null ? 'Campo obrigatório' : null,
                  ),
                  SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: cores['corDeFundo2'],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${listaDeOpcao[selecionado]}',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Divider(),
                        Container(
                          width: double.infinity,
                          height: (listaFlSpots.length < 2) ? null : 400,
                          padding: (listaFlSpots.length < 2)
                              ? EdgeInsets.all(10)
                              : EdgeInsets.only(right: 20, top: 20),
                          alignment: Alignment.center,
                          child: (listaFlSpots.length < 2)
                              ? Text(
                                  'Não há dados salvo o suficiente nesse período de tempo selecionado!',
                                  style: TextStyle(
                                    color: cores['corDeTexto'],
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              : LineChart(
                                  LineChartData(
                                    gridData: FlGridData(
                                      show: true,
                                      drawVerticalLine: false,
                                      getDrawingHorizontalLine: (value) =>
                                          FlLine(
                                            color: Colors.grey.withAlpha(100),
                                            strokeWidth: 1,
                                          ),
                                    ),
                                    titlesData: FlTitlesData(
                                      topTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: false,
                                        ),
                                      ),
                                      rightTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: false,
                                        ),
                                      ),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 45,
                                          interval: 1,
                                          getTitlesWidget: (value, meta) {
                                            if (value.toInt() >= 0 &&
                                                value.toInt() < dias.length) {
                                              return RotatedBox(
                                                quarterTurns: 3,
                                                child: Text(
                                                  dias[value.toInt()],
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: cores['corDeTexto'],
                                                  ),
                                                  maxLines: 1,
                                                  softWrap: false,
                                                ),
                                              );
                                            }
                                            return const Text('');
                                          },
                                        ),
                                      ),
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          reservedSize: 45,
                                          getTitlesWidget: (value, meta) {
                                            if (value == meta.max ||
                                                value == meta.min) {
                                              return const SizedBox.shrink();
                                            }
                                            if (value <
                                                (obterMaiorY(listaFlSpots) -
                                                    obterMenorY(
                                                      listaFlSpots,
                                                    ))) {
                                              return Center(
                                                child: Text(
                                                  '$value',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: cores['corDeTexto'],
                                                  ),
                                                  maxLines: 1,
                                                  softWrap: false,
                                                ),
                                              );
                                            }
                                            return const Text('');
                                          },
                                        ),
                                      ),
                                    ),
                                    lineTouchData: LineTouchData(
                                      enabled: true,
                                      touchTooltipData: LineTouchTooltipData(
                                        getTooltipColor: (touchedSpot) =>
                                            Colors.blueAccent,
                                        tooltipBorderRadius: BorderRadius.all(
                                          Radius.circular(12),
                                        ),
                                        getTooltipItems:
                                            (
                                              List<LineBarSpot> touchedBarSpots,
                                            ) {
                                              return touchedBarSpots.map((
                                                barSpot,
                                              ) {
                                                return LineTooltipItem(
                                                  barSpot.y.toStringAsFixed(2),
                                                  const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                );
                                              }).toList();
                                            },
                                      ),
                                    ),

                                    borderData: FlBorderData(
                                      show: true,
                                      border: Border(
                                        bottom: BorderSide(
                                          color: Colors.grey.withAlpha(200),
                                        ),
                                        left: BorderSide(
                                          color: Colors.grey.withAlpha(200),
                                        ),
                                      ),
                                    ),
                                    minX: 0,
                                    maxX: (double.parse('${dias.length}') - 1),
                                    minY: obterMenorY(listaFlSpots),
                                    maxY: obterMaiorY(listaFlSpots),
                                    clipData: const FlClipData.all(),
                                    lineBarsData: [
                                      LineChartBarData(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Colors.blueAccent,
                                            Colors.purple,
                                          ],
                                        ),
                                        spots: listaFlSpots,
                                        isCurved: true,
                                        barWidth: 1,
                                        dotData: FlDotData(show: false),
                                        belowBarData: BarAreaData(
                                          show: true,
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.blueAccent.withAlpha(100),
                                              Colors.purple.withAlpha(100),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  if (selecionado == 0) ...[
                    //Saldo==========================================================================================================================
                    Padding(
                      padding: EdgeInsetsGeometry.only(left: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (lista.isEmpty) ...[
                            Text(
                              'Lista De Saldo',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Nenhum Saldo Listado',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontSize: 17,
                              ),
                            ),
                          ] else ...[
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  listaDias = listaDias.reversed.toList();
                                  listagemOrdemNormal = !listagemOrdemNormal;
                                });
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    'Lista De Saldo',
                                    style: TextStyle(
                                      color: cores['corDeTexto'],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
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
                              itemCount: listaDias.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (BuildContext context, index2) {
                                DateTime dia = listaDias[index2];
                                List<Saldo> listaPorDia = lista
                                    .cast<Saldo>()
                                    .where(
                                      (element) => isSameDay(dia, element.dia),
                                    )
                                    .toList();
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.event,
                                          color: cores['corDeTexto'],
                                        ),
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
                                        Saldo saldo = listaPorDia[index];
                                        return Container(
                                          width: double.infinity,
                                          constraints: BoxConstraints(
                                            minHeight: 40,
                                          ),
                                          padding: EdgeInsets.all(10),
                                          margin: EdgeInsets.symmetric(
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: cores['corDeFundo2'],
                                            borderRadius: BorderRadius.circular(
                                              5,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  'R\$${saldo.saldo.toStringAsFixed(2)}',
                                                  style: TextStyle(
                                                    color: cores['corDeTexto'],
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  maxLines: 2,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ] else if (selecionado == 1) ...[
                    //Lucro==========================================================================================================================
                    Padding(
                      padding: EdgeInsetsGeometry.only(left: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (lista.isEmpty) ...[
                            Text(
                              'Lista De Lucro',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Nenhum Lucro Listado',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontSize: 17,
                              ),
                            ),
                          ] else ...[
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  listaDias = listaDias.reversed.toList();
                                  listagemOrdemNormal = !listagemOrdemNormal;
                                });
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    'Lista De Lucro',
                                    style: TextStyle(
                                      color: cores['corDeTexto'],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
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
                              itemCount: listaDias.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (BuildContext context, index2) {
                                DateTime dia = listaDias[index2];
                                List<Lucro> listaPorDia = lista
                                    .cast<Lucro>()
                                    .where(
                                      (element) => isSameDay(dia, element.dia),
                                    )
                                    .toList();
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.event,
                                          color: cores['corDeTexto'],
                                        ),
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
                                        Lucro lucro = listaPorDia[index];
                                        return Dismissible(
                                          key: ValueKey(lucro.id),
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
                                              verDetalhadoLucro(lucro.id, true);
                                            },
                                            child: Container(
                                              width: double.infinity,
                                              constraints: BoxConstraints(
                                                minHeight: 40,
                                              ),
                                              padding: EdgeInsets.all(10),
                                              margin: EdgeInsets.symmetric(
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: cores['corDeFundo2'],
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      '${lucro.nome} R\$${lucro.preco.toStringAsFixed(2)}',
                                                      style: TextStyle(
                                                        color:
                                                            cores['corDeTexto'],
                                                        overflow: TextOverflow
                                                            .ellipsis,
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
                                              lucro.id,
                                              true,
                                            );
                                            return resultado;
                                          },
                                          onDismissed: (direction) {
                                            setState(() {
                                              DateTime dia =
                                                  listaPorDia[index].dia;
                                              int idAgenda =
                                                  listaPorDia[index].id;
                                              int indexGeral = lista
                                                  .cast<Lucro>()
                                                  .indexWhere(
                                                    (element) =>
                                                        element.id == idAgenda,
                                                  );
                                              listaPorDia.removeAt(index);
                                              lista.cast<Lucro>().removeAt(
                                                indexGeral,
                                              );
                                              if (listaPorDia.isEmpty) {
                                                int indexData = listaDias
                                                    .indexWhere(
                                                      (element) => isSameDay(
                                                        element,
                                                        dia,
                                                      ),
                                                    );
                                                listaDias.removeAt(indexData);
                                              }
                                            });
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ] else if (selecionado == 2) ...[
                    //Prejuizo==========================================================================================================================
                    Padding(
                      padding: EdgeInsetsGeometry.only(left: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (lista.isEmpty) ...[
                            Text(
                              'Lista De Prejuízos',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Nenhum Prejuízo Listado',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontSize: 17,
                              ),
                            ),
                          ] else ...[
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  listaDias = listaDias.reversed.toList();
                                  listagemOrdemNormal = !listagemOrdemNormal;
                                });
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    'Lista De Prejuízo',
                                    style: TextStyle(
                                      color: cores['corDeTexto'],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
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
                              itemCount: listaDias.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (BuildContext context, index2) {
                                DateTime dia = listaDias[index2];
                                List<Prejuizo> listaPorDia = lista
                                    .cast<Prejuizo>()
                                    .where(
                                      (element) => isSameDay(dia, element.dia),
                                    )
                                    .toList();
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: 5),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.event,
                                          color: cores['corDeTexto'],
                                        ),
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
                                        Prejuizo prejuizo = listaPorDia[index];
                                        return Dismissible(
                                          key: ValueKey(prejuizo.id),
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
                                              verDetalhadoLucro(
                                                prejuizo.id,
                                                false,
                                              );
                                            },
                                            child: Container(
                                              width: double.infinity,
                                              constraints: BoxConstraints(
                                                minHeight: 40,
                                              ),
                                              padding: EdgeInsets.all(10),
                                              margin: EdgeInsets.symmetric(
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: cores['corDeFundo2'],
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      '${prejuizo.nome} R\$${prejuizo.preco.toStringAsFixed(2)}',
                                                      style: TextStyle(
                                                        color:
                                                            cores['corDeTexto'],
                                                        overflow: TextOverflow
                                                            .ellipsis,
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
                                              prejuizo.id,
                                              false,
                                            );
                                            return resultado;
                                          },
                                          onDismissed: (direction) {
                                            setState(() {
                                              DateTime dia =
                                                  listaPorDia[index].dia;
                                              int idAgenda =
                                                  listaPorDia[index].id;
                                              int indexGeral = lista
                                                  .cast<Prejuizo>()
                                                  .indexWhere(
                                                    (element) =>
                                                        element.id == idAgenda,
                                                  );
                                              listaPorDia.removeAt(index);
                                              lista.cast<Prejuizo>().removeAt(
                                                indexGeral,
                                              );
                                              if (listaPorDia.isEmpty) {
                                                int indexData = listaDias
                                                    .indexWhere(
                                                      (element) => isSameDay(
                                                        element,
                                                        dia,
                                                      ),
                                                    );
                                                listaDias.removeAt(indexData);
                                              }
                                            });
                                          },
                                        );
                                      },
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ],
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        onTap: (int index) {
          setState(() {
            listagemOrdemNormal = true;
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
            icon: Icon(Icons.account_balance_wallet_outlined),
            label: 'Saldo',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'Lucro',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_down),
            label: 'Prejuízos',
          ),
        ],
      ),
      floatingActionButton: (floatingButton)
          ? FloatingActionButton(
              onPressed: () {
                if (selecionado == 0) {
                } else if (selecionado == 1) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Crialucropage(homeOrLucro: false),
                    ),
                  );
                } else if (selecionado == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          Criaprejuizopage(homeOrPreju: false),
                    ),
                  );
                }
              },
              backgroundColor: cores['corDeBotao'],
              child: Icon(Icons.add, color: Colors.white),
            )
          : null,
      drawer: Drawergeral(),
      appBar: Appbargeral(titulo: 'Evolução do saldo'),
    );
  }
}
