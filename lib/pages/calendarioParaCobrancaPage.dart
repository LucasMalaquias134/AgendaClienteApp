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
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class Calendarioparacobrancapage extends StatefulWidget {
  const new({super.key});

  @override
  State<Calendarioparacobrancapage> createState() =>
      _CalendarioparacobrancapageState();
}

class _CalendarioparacobrancapageState
    extends State<Calendarioparacobrancapage> {
  DateTime? diaSelecionado;
  DateTime diaFocado = DateTime.now();

  List<Agendamento> listaAgendamento = [];
  List<Agendamento> listaAgendamentoCompleto = [];

  List<Cliente> listaClientes = [];
  List<Servico> listaServico = [];

  bool listagemOrdemNormal = true;

  bool carregando = true;

  Future<void> carregarDados() async {
    try {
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

      setState(() {
        listaAgendamentoCompleto = agendamentoListaCompletoNovo;
        listaAgendamento = agendamentoListaNovo;

        listaServico = servicoLista;
        listaClientes = clienteLista;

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

  bool eDiaEspecialAgenda(DateTime day) {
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

                            if (eDiaEspecialAgenda(day)) {
                              return containerNovo(Colors.amber);
                            }
                            return null;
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

                            if (eDiaEspecialAgenda(day)) {
                              return containerNovo(Colors.amber);
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ),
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
                          listagemOrdemNormal = !listagemOrdemNormal;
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
                            (listagemOrdemNormal)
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
                        return GestureDetector(
                          onTap: () {
                            Navigator.pop(context, (
                              agendamento.id,
                              '${DateFormat('dd/MM/yyyy à HH:mm').format(agendamento.dia)} ${listaServico[indiceServico].nome} ${(agendamento.desconto != null) ? 'R\$${(listaServico[indiceServico].preco - agendamento.desconto!).toStringAsFixed(2)}' : 'R\$${listaServico[indiceServico].preco.toStringAsFixed(2)}'} ${listaClientes[indiceCliente].nome}',
                              agendamento.dia,
                            ));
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
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),

      appBar: Appbargeral(titulo: 'Selecione uma Agenda', leading: true),
      drawer: Drawergeral(),
    );
  }
}
