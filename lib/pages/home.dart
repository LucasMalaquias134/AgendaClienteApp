import 'package:agendacliente/ajudantes/appbargeral.dart';
import 'package:agendacliente/ajudantes/cores.dart';
import 'package:agendacliente/ajudantes/drawergeral.dart';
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

class Home extends StatefulWidget {
  final DateTime? diaSugestao;
  const new({this.diaSugestao, super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  DateTime? diaSelecionado;
  DateTime diaFocado = DateTime.now();

  late List<bool> listaCheckboxes;

  bool carregando = true;

  List<Agendamento> listaAgendamento = [];
  List<Agendamento> listaAgendamentoCompleto = [];
  List<Cliente> listaClientes = [];
  List<Servico> listaServico = [];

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
      listaCheckboxes = agendamentoListaNovo.map((e) => e.concluido).toList();
      setState(() {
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

  bool eDiaEspecial(DateTime day) {
    return listaAgendamentoCompleto.any((d) => isSameDay(d.dia, day));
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

                        onDaySelected:
                            (diaSelecionadoVariavel, diaFocadoVariavel) async {
                              try {
                                List<Agendamento> agendamentoListaNovo =
                                    await Agendacontroller.listarAgendamento(
                                      diaSelecionadoVariavel,
                                    );
                                setState(() {
                                  listaCheckboxes = agendamentoListaNovo
                                      .map((e) => e.concluido)
                                      .toList();
                                  listaAgendamento = agendamentoListaNovo;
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
                            if (eDiaEspecial(day)) {
                              return Container(
                                margin: const EdgeInsets.all(6.0),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.amber,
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
                            return null;
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Seus Agendamentos ${DateFormat('dd/MM/yyyy').format((diaSelecionado ?? diaFocado))}',
                    style: TextStyle(
                      color: cores['corDeTexto'],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  if (listaAgendamento.isEmpty) ...[
                    Text(
                      'Não há nenhum agendamento para esse dia',
                      style: TextStyle(color: cores['corDeTexto']),
                    ),
                  ] else ...[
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
                              margin: EdgeInsets.all(5),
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
                          onDismissed: (direction) {
                            setState(() {
                              listaAgendamento.removeAt(index);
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
                ],
              ),
            ),

      drawer: Drawergeral(),
      appBar: Appbargeral(titulo: 'Sua Agenda'),
    );
  }
}
