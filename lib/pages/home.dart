import 'package:agendacliente/ajudantes/appbargeral.dart';
import 'package:agendacliente/ajudantes/cores.dart';
import 'package:agendacliente/ajudantes/drawergeral.dart';
import 'package:agendacliente/controle/agendaController.dart';
import 'package:agendacliente/controle/clientesController.dart';
import 'package:agendacliente/controle/cobrancaController.dart';
import 'package:agendacliente/controle/lucroController.dart';
import 'package:agendacliente/controle/prejuizoController.dart';
import 'package:agendacliente/controle/saldoController.dart';
import 'package:agendacliente/controle/servicosController.dart';
import 'package:agendacliente/modelo/classes/agendamento.dart';
import 'package:agendacliente/modelo/classes/clientes.dart';
import 'package:agendacliente/modelo/classes/cobranca.dart';
import 'package:agendacliente/modelo/classes/lucro.dart';
import 'package:agendacliente/modelo/classes/prejuizo.dart';
import 'package:agendacliente/modelo/classes/saldo.dart';
import 'package:agendacliente/modelo/classes/servicos.dart';
import 'package:agendacliente/modelo/singleton.dart';
import 'package:agendacliente/pages/agendaDetalhadamente.dart';
import 'package:agendacliente/pages/cobrancaPage.dart';
import 'package:agendacliente/pages/criaagendamentoPage.dart';
import 'package:agendacliente/pages/crialucroPage.dart';
import 'package:agendacliente/pages/criaprejuizoPage.dart';
import 'package:agendacliente/pages/editaCobrancaPage.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class Home extends StatefulWidget {
  final DateTime? diaSugestao;
  const new({this.diaSugestao, super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  DateTime? diaSelecionado;
  DateTime diaFocado = DateTime.now();

  bool listagemOrdemNormalAgendas = true;
  bool listagemOrdemNormalCobranca = true;
  bool listagemOrdemNormalLucro = true;
  bool listagemOrdemNormalPrejuizo = true;

  late List<bool> listaCheckboxes;

  bool carregando = true;

  List<Agendamento> listaAgendamento = [];
  List<Agendamento> listaAgendamentoCompleto = [];

  List<Cliente> listaClientes = [];
  List<Servico> listaServico = [];

  List<Cobranca> listaCobranca = [];
  List<Cobranca> listaCobrancaCompleta = [];

  List<Lucro> listaLucro = [];
  List<Lucro> listaLucroCompleto = [];

  List<Prejuizo> listaPrejuizo = [];
  List<Prejuizo> listaPrejuizoCompleto = [];

  Saldo? saldo;

  Future<void> carregarDados() async {
    try {
      diaSelecionado = widget.diaSugestao;

      List<Agendamento> agendamentoListaNovo =
          await Agendacontroller.listarAgendamento(
            (diaSelecionado ?? diaFocado),
          );

      List<Agendamento> agendamentoListaCompletoNovo =
          await Agendacontroller.listarAgendamentoCompleto();

      List<Cliente> clienteLista = await Clientescontroller.carregarClientes(
        null,
      );

      List<Servico> servicoLista = await Servicoscontroller.carregarServicos(
        null,
      );

      List<Cobranca> listaCobrancaNova =
          await Cobrancacontroller.carregarCobrancasEspecificas(
            diaSelecionado ?? diaFocado,
          );

      List<Cobranca> listaCobrancaCompletaNova =
          await Cobrancacontroller.carregarCobrancas(null, 0);

      List<Lucro> listaLucroNova =
          await Lucrocontroller.carregarLucrosEspecificos(
            diaSelecionado ?? diaFocado,
          );

      List<Lucro> listLucroCompletaNova =
          await Lucrocontroller.carregarLucros();

      List<Prejuizo> listPrejuizoNova =
          await Prejuizocontroller.carregarPrejuizoEspecificos(
            diaSelecionado ?? diaFocado,
          );

      List<Prejuizo> listPrejuizoCompletaNova =
          await Prejuizocontroller.carregarPrejuizos();

      Saldo? saldoNovo = await Saldocontroller.carregarSaldoEspecifico(
        diaSelecionado ?? diaFocado,
      );

      listaCheckboxes = agendamentoListaNovo.map((e) => e.concluido).toList();
      setState(() {
        saldo = saldoNovo;

        listaPrejuizo = listPrejuizoNova;
        listaPrejuizoCompleto = listPrejuizoCompletaNova;

        listaCobranca = listaCobrancaNova;
        listaCobrancaCompleta = listaCobrancaCompletaNova;

        listaLucro = listaLucroNova;
        listaLucroCompleto = listLucroCompletaNova;

        listaServico = servicoLista;
        listaClientes = clienteLista;

        listaAgendamentoCompleto = agendamentoListaCompletoNovo;
        listaAgendamento = agendamentoListaNovo;

        carregando = false;
      });
    } catch (e) {
      print("Sem dados persistidos ( metodo carregar dados ) $e");
    }
  }

  Future<bool> enviar(int id) async {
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
  void initState() {
    super.initState();
    carregarDados();
  }

  bool podeAgenda = true;
  bool podeLucro = true;
  bool podePrejuizo = true;
  bool podeCobranca = true;

  bool eDiaEspecialAgenda(DateTime day) {
    return (podeAgenda &&
        listaAgendamentoCompleto.any((d) => isSameDay(d.dia, day)));
  }

  bool eDiaEspecialLucro(DateTime day) {
    return (podeLucro && listaLucroCompleto.any((d) => isSameDay(d.dia, day)));
  }

  bool eDiaEspecialPrejuizo(DateTime day) {
    return (podePrejuizo &&
        listaPrejuizoCompleto.any((d) => isSameDay(d.dia, day)));
  }

  bool eDiaEspecialCobranca(DateTime day) {
    return (podeCobranca &&
        (listaCobrancaCompleta.any(
              (element) => element.diaSerPago.any(
                (element2) => isSameDay(element2, day),
              ),
            ) ||
            listaCobrancaCompleta.any(
              (element) => isSameDay(element.diaFoiPedido, day),
            )));
  }

  Future<void> verDetalhado(
    String nome,
    String? desc,
    double preco,
    bool lucroOrPreju,
  ) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: (PrefsService.instance.cor == 1)
              ? Color.fromARGB(255, 36, 23, 76)
              : Colors.white,
          title: Text(
            lucroOrPreju ? 'Lucro' : 'Prejuízo',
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
                  nome,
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
                  'R\$${preco.toStringAsFixed(2)}',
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
                  (desc != null && desc.trim().isNotEmpty)
                      ? desc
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

  Future<bool> enviar2(int id, bool lucroOrPreju) async {
    int indice = -1;
    if (lucroOrPreju) {
      indice = listaLucro.indexWhere((item) => item.id == id);
    } else {
      indice = listaPrejuizo.indexWhere((item) => item.id == id);
    }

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
            'Realmente deseja apagar o ${(lucroOrPreju) ? 'lucro' : 'prejuízo'} do dia ${DateFormat('dd/MM/yyyy').format((lucroOrPreju) ? (listaLucro[indice].dia) : (listaPrejuizo[indice].dia))} ?',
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

  Future<bool> enviar3(int id) async {
    int indice = listaCobranca.indexWhere((item) => item.id == id);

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
            'Realmente deseja apagar a cobrança ${listaCobranca[indice]} do dia ${DateFormat('dd/MM/yyyy').format(listaCobranca[indice].diaFoiPedido)} ?',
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
                  Container(
                    decoration: BoxDecoration(
                      color: cores['corDeFundo2'],
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: Padding(
                      padding: EdgeInsetsGeometry.all(10),
                      child: TableCalendar(
                        locale: 'pt_BR',
                        firstDay: DateTime.now().add(Duration(days: -365)),
                        lastDay: DateTime.now().add(Duration(days: 365)),
                        focusedDay: diaFocado,

                        headerStyle: HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          titleTextStyle: TextStyle(
                            color: cores['corDeTexto'],
                            fontWeight: FontWeight.bold,
                          ),
                          leftChevronIcon: Icon(
                            Icons.chevron_left,
                            color: cores['corDeTexto'],
                            fontWeight: FontWeight.bold,
                          ),
                          rightChevronIcon: Icon(
                            Icons.chevron_right,
                            color: cores['corDeTexto'],
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        daysOfWeekStyle: DaysOfWeekStyle(
                          weekdayStyle: TextStyle(
                            color: cores['corDeTexto'],
                            fontWeight: FontWeight.bold,
                          ),
                          weekendStyle: TextStyle(
                            color: cores['corDeTexto'],
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        calendarStyle: CalendarStyle(
                          defaultTextStyle: TextStyle(
                            color: cores['corDeTexto'],
                          ),
                          weekendTextStyle: TextStyle(
                            color: cores['corDeBotao'],
                          ),
                          outsideTextStyle: TextStyle(color: Colors.grey),
                          todayTextStyle: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          selectedTextStyle: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        selectedDayPredicate: (day) {
                          return isSameDay(diaSelecionado, day);
                        },

                        onDaySelected: (diaSelecionadoVariavel, diaFocadoVariavel) async {
                          try {
                            List<Agendamento> agendamentoListaNovo =
                                await Agendacontroller.listarAgendamento(
                                  diaSelecionadoVariavel,
                                );
                            List<Cobranca> listaCobrancaNova =
                                await Cobrancacontroller.carregarCobrancasEspecificas(
                                  diaSelecionadoVariavel,
                                );
                            List<Lucro> listaLucroNova =
                                await Lucrocontroller.carregarLucrosEspecificos(
                                  diaSelecionadoVariavel,
                                );
                            List<Prejuizo> listaPrejuizoNova =
                                await Prejuizocontroller.carregarPrejuizoEspecificos(
                                  diaSelecionadoVariavel,
                                );
                            Saldo? saldoNovo =
                                await Saldocontroller.carregarSaldoEspecifico(
                                  diaSelecionadoVariavel,
                                );
                            setState(() {
                              listaCheckboxes = agendamentoListaNovo
                                  .map((e) => e.concluido)
                                  .toList();

                              listaAgendamento = agendamentoListaNovo;
                              listaCobranca = listaCobrancaNova;
                              listaLucro = listaLucroNova;
                              listaPrejuizo = listaPrejuizoNova;
                              saldo = saldoNovo;

                              diaSelecionado = diaSelecionadoVariavel;
                            });
                          } catch (e) {
                            print("erro aqui no OnDay Selected $e");
                          }
                        },

                        onPageChanged: (diaFocadoVariavel) {
                          diaFocado = diaFocadoVariavel;
                        },

                        calendarBuilders: CalendarBuilders(
                          defaultBuilder: (context, day, focusedDay) {
                            Container containerNovo(Color cor) {
                              return Container(
                                margin: const EdgeInsets.all(6.0),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: cor,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${day.day}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            }

                            bool temLucro = eDiaEspecialLucro(day);
                            bool temAgenda = eDiaEspecialAgenda(day);
                            bool temPrejuizo = eDiaEspecialPrejuizo(day);
                            bool temCobranca = eDiaEspecialCobranca(day);

                            MaterialColor? cor = switch ((
                              temAgenda,
                              temLucro,
                              temPrejuizo,
                              temCobranca,
                            )) {
                              (true, true, true, true) => Colors.purple,

                              (false, true, true, false) => Colors.blue,

                              (true, true, true, false) => Colors.cyan,
                              (false, true, true, true) => Colors.cyan,
                              (true, false, true, true) => Colors.cyan,
                              (true, true, false, true) => Colors.cyan,

                              (true, true, false, false) => Colors.orange,
                              (true, false, true, false) => Colors.orange,
                              (true, false, false, true) => Colors.orange,
                              (false, false, true, true) => Colors.orange,
                              (false, true, false, true) => Colors.orange,

                              (true, false, false, false) => Colors.yellow,
                              (false, true, false, false) => Colors.green,
                              (false, false, true, false) => Colors.red,
                              (false, false, false, true) => Colors.indigo,
                              _ => null,
                            };

                            return cor != null ? containerNovo(cor) : null;
                          },
                          todayBuilder: (context, day, focusedDay) {
                            Container containerNovo(Color cor) {
                              return Container(
                                margin: const EdgeInsets.all(6.0),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: cor,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${day.day}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            }

                            bool temLucro = eDiaEspecialLucro(day);
                            bool temAgenda = eDiaEspecialAgenda(day);
                            bool temPrejuizo = eDiaEspecialPrejuizo(day);
                            bool temCobranca = eDiaEspecialCobranca(day);

                            MaterialColor? cor = switch ((
                              temAgenda,
                              temLucro,
                              temPrejuizo,
                              temCobranca,
                            )) {
                              (true, true, true, true) => Colors.purple,

                              (false, true, true, false) => Colors.blue,

                              (true, true, false, false) => Colors.orange,
                              (true, false, true, false) => Colors.orange,
                              (true, false, false, true) => Colors.orange,
                              (false, false, true, true) => Colors.orange,
                              (false, true, false, true) => Colors.orange,

                              (true, false, false, false) => Colors.yellow,
                              (false, true, false, false) => Colors.green,
                              (false, false, true, false) => Colors.red,
                              (false, false, false, true) => Colors.indigo,
                              _ => null,
                            };

                            return cor != null ? containerNovo(cor) : null;
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 5),
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: cores['corDeFundo2'],
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Listagem do Calendário',
                          style: TextStyle(
                            color: cores['corDeTexto'],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Transform.scale(
                              scale: 0.9,
                              child: Switch(
                                value: podeAgenda,
                                onChanged: (bool novoValor) async {
                                  setState(() {
                                    podeAgenda = novoValor;
                                  });
                                },
                                activeThumbColor: Colors.yellow,
                              ),
                            ),

                            Transform.scale(
                              scale: 0.9,
                              child: Switch(
                                value: podeCobranca,
                                onChanged: (bool novoValor) async {
                                  setState(() {
                                    podeCobranca = novoValor;
                                  });
                                },
                                activeThumbColor: Colors.indigo,
                              ),
                            ),

                            Transform.scale(
                              scale: 0.9,
                              child: Switch(
                                value: podeLucro,
                                onChanged: (bool novoValor) async {
                                  setState(() {
                                    podeLucro = novoValor;
                                  });
                                },
                                activeThumbColor: Colors.green,
                              ),
                            ),

                            Transform.scale(
                              scale: 0.9,
                              child: Switch(
                                value: podePrejuizo,
                                onChanged: (bool novoValor) async {
                                  setState(() {
                                    podePrejuizo = novoValor;
                                  });
                                },
                                activeThumbColor: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  //Agendamentos===========================================================================================
                  SizedBox(height: 20),
                  if (listaAgendamento.isEmpty) ...[
                    Text(
                      'Seus Agendamentos ${DateFormat('dd/MM/yyyy').format((diaSelecionado ?? diaFocado))}',
                      style: TextStyle(
                        color: cores['corDeTexto'],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Divider(),
                    SizedBox(height: 5),
                    Text(
                      'Não há nenhum agendamento para esse dia',
                      style: TextStyle(
                        color: cores['corDeTexto'],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ] else ...[
                    TextButton(
                      onPressed: () {
                        setState(() {
                          listaAgendamento = listaAgendamento.reversed.toList();
                          listagemOrdemNormalAgendas =
                              !listagemOrdemNormalAgendas;
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              'Seus Agendamentos ${DateFormat('dd/MM/yyyy').format((diaSelecionado ?? diaFocado))}',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            (listagemOrdemNormalAgendas)
                                ? Icons.arrow_drop_down
                                : Icons.arrow_drop_up,
                            color: cores['corDeBotao'],
                            size: 30,
                          ),
                        ],
                      ),
                    ),
                    Divider(),
                    ListView.builder(
                      itemCount: listaAgendamento.length,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: (BuildContext context, index) {
                        final agendamento = listaAgendamento[index];
                        final int indiceCliente = listaClientes.indexWhere(
                          (item) =>
                              item.id == listaAgendamento[index].clienteID,
                        );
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
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => Agendadetalhadamente(
                                    agendamento: agendamento,
                                  ),
                                ),
                              );
                              List<Agendamento> agendamentoListaNovo =
                                  await Agendacontroller.listarAgendamento(
                                    (diaSelecionado ?? diaFocado),
                                  );
                              setState(() {
                                listaAgendamento = agendamentoListaNovo;
                              });
                            },
                            child: Container(
                              width: double.infinity,
                              margin: EdgeInsets.all(2.5),
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: cores['corDeFundo2'],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    activeColor: cores['corDeBotao'],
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
                                      '${DateFormat('HH:mm').format(agendamento.dia)} ${listaServico[indiceServico].nome} ${(agendamento.desconto != null) ? 'R\$${(listaServico[indiceServico].preco - agendamento.desconto!).toStringAsFixed(2)}' : 'R\$${listaServico[indiceServico].preco.toStringAsFixed(2)}'} ${listaClientes[indiceCliente].nome}',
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
                            bool resultado = await enviar(agendamento.id);
                            return resultado;
                          },
                          onDismissed: (direction) async {
                            int indexCompleto = listaAgendamentoCompleto
                                .indexWhere(
                                  (element) =>
                                      element.id == listaAgendamento[index].id,
                                );
                            setState(() {
                              listaAgendamento.removeAt(index);
                              listaAgendamentoCompleto.removeAt(indexCompleto);
                              listaCheckboxes.removeAt(index);
                            });
                          },
                        );
                      },
                    ),
                  ],
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Criaagendamentopage(
                                data: (diaSelecionado ?? diaFocado),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: cores['corDeBotao'],
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          width: 40,
                          height: 40,
                          child: Icon(Icons.add, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  //Cobrancas========================================================================================
                  if (listaCobranca.isEmpty) ...[
                    Text(
                      'Suas Cobranças ${DateFormat('dd/MM/yyyy').format((diaSelecionado ?? diaFocado))}',
                      style: TextStyle(
                        color: cores['corDeTexto'],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Divider(),
                    SizedBox(height: 5),
                    Text(
                      'Não há nenhuma cobrança para esse dia',
                      style: TextStyle(
                        color: cores['corDeTexto'],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ] else ...[
                    TextButton(
                      onPressed: () {
                        setState(() {
                          listaCobranca = listaCobranca.reversed.toList();
                          listagemOrdemNormalCobranca =
                              !listagemOrdemNormalCobranca;
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              'Suas Cobranças ${DateFormat('dd/MM/yyyy').format((diaSelecionado ?? diaFocado))}',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            (listagemOrdemNormalCobranca)
                                ? Icons.arrow_drop_down
                                : Icons.arrow_drop_up,
                            color: cores['corDeBotao'],
                            size: 30,
                          ),
                        ],
                      ),
                    ),
                    Divider(),
                    ListView.builder(
                      itemCount: listaCobranca.length,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: (BuildContext context, index) {
                        Cobranca cobranca = listaCobranca[index];
                        return Dismissible(
                          key: ValueKey(cobranca.id),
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
                                  builder: (context) =>
                                      Editacobrancapage(cobranca: cobranca),
                                ),
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              constraints: BoxConstraints(minHeight: 40),
                              padding: EdgeInsets.all(10),
                              margin: EdgeInsets.symmetric(vertical: 5),
                              decoration: BoxDecoration(
                                color: cores['corDeFundo2'],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${cobranca.nome} R\$${cobranca.preco.toStringAsFixed(2)} / ${cobranca.parcelas}',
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
                            int indexCompleto = listaCobrancaCompleta
                                .indexWhere(
                                  (element) => element.id == cobranca.id,
                                );
                            setState(() {
                              listaCobranca.removeAt(index);
                              listaCobrancaCompleta.removeAt(indexCompleto);
                            });
                          },
                        );
                      },
                    ),
                  ],
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Cobrancapage(
                                diaSugestao: (diaSelecionado ?? diaFocado),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: cores['corDeBotao'],
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          width: 40,
                          height: 40,
                          child: Icon(Icons.add, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  //Lucros===========================================================================================

                  if (listaLucro.isEmpty) ...[
                    Text(
                      'Lucros do dia ${DateFormat('dd/MM/yyyy').format((diaSelecionado ?? diaFocado))}',
                      style: TextStyle(
                        color: cores['corDeTexto'],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Divider(),
                    SizedBox(height: 5),
                    Text(
                      'Não há nenhum lucro marcado nesse dia',
                      style: TextStyle(
                        color: cores['corDeTexto'],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ] else ...[
                    TextButton(
                      onPressed: () {
                        setState(() {
                          listaLucro = listaLucro.reversed.toList();
                          listagemOrdemNormalLucro = !listagemOrdemNormalLucro;
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              'Lucros do dia ${DateFormat('dd/MM/yyyy').format((diaSelecionado ?? diaFocado))}',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            (listagemOrdemNormalLucro)
                                ? Icons.arrow_drop_down
                                : Icons.arrow_drop_up,
                            color: cores['corDeBotao'],
                            size: 30,
                          ),
                        ],
                      ),
                    ),
                    Divider(),
                    ListView.builder(
                      itemCount: listaLucro.length,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: (BuildContext context, index) {
                        final lucro = listaLucro[index];
                        return Dismissible(
                          key: ValueKey(lucro.id),
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.only(left: 20),
                            child: Icon(Icons.delete, color: Colors.white),
                          ),
                          child: GestureDetector(
                            onTap: () async {
                              verDetalhado(
                                lucro.nome,
                                lucro.descricao,
                                lucro.preco,
                                true,
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              margin: EdgeInsets.all(2.5),
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: cores['corDeFundo2'],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${DateFormat('dd/MM/yyyy').format(lucro.dia)} ${lucro.nome}  R\$${lucro.preco.toStringAsFixed(2)}',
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
                            bool resultado = await enviar2(lucro.id, true);
                            return resultado;
                          },
                          onDismissed: (direction) async {
                            int indexCompleto = listaLucroCompleto.indexWhere(
                              (element) => element.id == listaLucro[index].id,
                            );
                            Saldo? saldoNovo =
                                await Saldocontroller.carregarSaldoEspecifico(
                                  diaSelecionado ?? diaFocado,
                                );
                            setState(() {
                              saldo = saldoNovo;
                              listaLucro.removeAt(index);
                              listaLucroCompleto.removeAt(indexCompleto);
                            });
                          },
                        );
                      },
                    ),
                  ],
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Crialucropage(
                                sugestao: (diaSelecionado ?? diaFocado),
                                homeOrLucro: true,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: cores['corDeBotao'],
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          width: 40,
                          height: 40,
                          child: Icon(Icons.add, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  //Prejuizos===========================================================================================
                  if (listaPrejuizo.isEmpty) ...[
                    Text(
                      'Prejuízos do dia ${DateFormat('dd/MM/yyyy').format((diaSelecionado ?? diaFocado))}',
                      style: TextStyle(
                        color: cores['corDeTexto'],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Divider(),
                    SizedBox(height: 5),
                    Text(
                      'Não há nenhum prejuízo marcado nesse dia',
                      style: TextStyle(
                        color: cores['corDeTexto'],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ] else ...[
                    TextButton(
                      onPressed: () {
                        setState(() {
                          listaPrejuizo = listaPrejuizo.reversed.toList();
                          listagemOrdemNormalPrejuizo =
                              !listagemOrdemNormalPrejuizo;
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              'Prejuízos do dia ${DateFormat('dd/MM/yyyy').format((diaSelecionado ?? diaFocado))}',
                              style: TextStyle(
                                color: cores['corDeTexto'],
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ),
                          SizedBox(width: 2),
                          Icon(
                            (listagemOrdemNormalPrejuizo)
                                ? Icons.arrow_drop_down
                                : Icons.arrow_drop_up,
                            color: cores['corDeBotao'],
                            size: 30,
                          ),
                        ],
                      ),
                    ),
                    Divider(),
                    ListView.builder(
                      itemCount: listaPrejuizo.length,
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: (BuildContext context, index) {
                        final prejuizo = listaPrejuizo[index];
                        return Dismissible(
                          key: ValueKey(prejuizo.id),
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.only(left: 20),
                            child: Icon(Icons.delete, color: Colors.white),
                          ),
                          child: GestureDetector(
                            onTap: () async {
                              verDetalhado(
                                prejuizo.nome,
                                prejuizo.descricao,
                                prejuizo.preco,
                                false,
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              margin: EdgeInsets.all(2.5),
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: cores['corDeFundo2'],
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${DateFormat('dd/MM/yyyy').format(prejuizo.dia)} ${prejuizo.nome}  R\$${prejuizo.preco.toStringAsFixed(2)}',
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
                            bool resultado = await enviar2(prejuizo.id, false);
                            return resultado;
                          },
                          onDismissed: (direction) async {
                            int indexCompleto = listaPrejuizoCompleto
                                .indexWhere(
                                  (element) =>
                                      element.id == listaPrejuizo[index].id,
                                );
                            Saldo? saldoNovo =
                                await Saldocontroller.carregarSaldoEspecifico(
                                  diaSelecionado ?? diaFocado,
                                );
                            setState(() {
                              saldo = saldoNovo;
                              listaPrejuizo.removeAt(index);
                              listaPrejuizoCompleto.removeAt(indexCompleto);
                            });
                          },
                        );
                      },
                    ),
                  ],
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Criaprejuizopage(
                                sugestao: (diaSelecionado ?? diaFocado),
                                homeOrPreju: true,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: cores['corDeBotao'],
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          width: 40,
                          height: 40,
                          child: Icon(Icons.add, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  //Saldo===========================================================================================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'Saldo do dia ${DateFormat('dd/MM/yyyy').format((diaSelecionado ?? diaFocado))}',
                        style: TextStyle(
                          color: cores['corDeTexto'],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Divider(),
                  if (saldo == null) ...[
                    Text(
                      'Não há Saldo nesse dia',
                      style: TextStyle(
                        color: cores['corDeTexto'],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: cores['corDeFundo2'],
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'R\$${saldo!.saldo.toStringAsFixed(2)}',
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
                  ],
                ],
              ),
            ),

      drawer: Drawergeral(),
      appBar: Appbargeral(titulo: 'Sua Agenda'),
    );
  }
}
