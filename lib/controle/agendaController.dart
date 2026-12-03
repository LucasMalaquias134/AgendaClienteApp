import 'package:agendacliente/modelo/classes/agendamento.dart';
import 'package:agendacliente/modelo/local_storage_service.dart';

class Agendacontroller {
  static Future<List<Agendamento>> listarAgendamento(DateTime dia) async {
    try {
      List<Agendamento> agendamentoLista =
          await LocalStorageService.carregarAgendamento();

      List<Agendamento> agendamentoEspecifico = agendamentoLista.where((
        element,
      ) {
        return element.dia.year == dia.year &&
            element.dia.month == dia.month &&
            element.dia.day == dia.day;
      }).toList();

      agendamentoEspecifico.sort((a, b) => a.dia.compareTo(b.dia));

      return agendamentoEspecifico;
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<List<Agendamento>> listarAgendamentoCompleto() async {
    try {
      List<Agendamento> agendamentoLista =
          await LocalStorageService.carregarAgendamento();

      agendamentoLista.sort((a, b) => a.dia.compareTo(b.dia));

      return agendamentoLista;
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<bool> salvarAgendamentos(
    DateTime dia,
    int idCliente,
    int idServico,
    double? desconto,
    bool concluido,
  ) async {
    try {
      List<Agendamento> agendamentoLista =
          await LocalStorageService.carregarAgendamento();
      Agendamento agendamentoNovo = Agendamento(
        id: DateTime.now().millisecondsSinceEpoch,
        dia: dia,
        servicoID: idServico,
        clienteID: idCliente,
        desconto: desconto,
        concluido: concluido,
      );
      agendamentoLista.add(agendamentoNovo);
      await LocalStorageService.salvarAgendamento(agendamentoLista);
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<bool> apagarAgenda(int id) async {
    try {
      List<Agendamento> listaAgenda =
          await LocalStorageService.carregarAgendamento();

      listaAgenda.removeWhere((element) => element.id == id);

      await LocalStorageService.salvarAgendamento(listaAgenda);
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<bool> escutadorDeApagadores(
    int? idCliente,
    int? idServico,
  ) async {
    try {
      List<Agendamento> listaAgenda =
          await LocalStorageService.carregarAgendamento();

      if (idCliente != null) {
        listaAgenda.removeWhere((element) => element.clienteID == idCliente);
        await LocalStorageService.salvarAgendamento(listaAgenda);
        return true;
      }

      if (idServico != null) {
        listaAgenda.removeWhere((element) => element.servicoID == idServico);
        await LocalStorageService.salvarAgendamento(listaAgenda);
        return true;
      }
      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<bool> marcadorDeConcluido(int id) async {
    try {
      List<Agendamento> agendamentoLista =
          await LocalStorageService.carregarAgendamento();

      Agendamento agendamento = agendamentoLista.firstWhere(
        (element) => element.id == id,
      );

      agendamento.concluido = !(agendamento.concluido);

      await LocalStorageService.salvarAgendamento(agendamentoLista);
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<List<Agendamento>> listarAgendasPorCliente(int id) async {
    try {
      List<Agendamento> agendamentoLista =
          await LocalStorageService.carregarAgendamento();

      List<Agendamento> clienteListaAgendas = agendamentoLista
          .where((element) => element.clienteID == id)
          .toList();

      clienteListaAgendas.sort((a, b) => a.dia.compareTo(b.dia));

      return clienteListaAgendas;
    } catch (e) {
      print(e);
      return [];
    }
  }
}
