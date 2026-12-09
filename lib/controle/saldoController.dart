import 'package:agendacliente/modelo/classes/lucro.dart';
import 'package:agendacliente/modelo/classes/prejuizo.dart';
import 'package:agendacliente/modelo/classes/saldo.dart';
import 'package:agendacliente/modelo/local_storage_service.dart';
import 'package:table_calendar/table_calendar.dart';

class Saldocontroller {
  static Future<Saldo?> carregarSaldoEspecifico(DateTime dia) async {
    try {
      List<Saldo> saldoLista = await LocalStorageService.carregarSaldos();

      if (saldoLista.isEmpty) {
        return null;
      } else {
        bool existe = saldoLista.any((element) => isSameDay(element.dia, dia));

        if (existe) {
          Saldo saldoEspecifico = saldoLista.firstWhere(
            (element) => isSameDay(element.dia, dia),
          );
          return saldoEspecifico;
        } else {
          return null;
        }
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  static Future<bool> escutadorDeApagador(DateTime dia) async {
    try {
      List<Lucro> listaLucro = await LocalStorageService.carregarLucros();
      List<Prejuizo> listaPrejuizo =
          await LocalStorageService.carregarPrejuizos();
      List<Saldo> listaSaldo = await LocalStorageService.carregarSaldos();

      bool resultadoLucro = listaLucro.any(
        (element) => isSameDay(element.dia, dia),
      );
      bool resultadoPrejuizo = listaPrejuizo.any(
        (element) => isSameDay(element.dia, dia),
      );

      if (resultadoPrejuizo == false && resultadoLucro == false) {
        int index = listaSaldo.indexWhere(
          (element) => isSameDay(element.dia, dia),
        );
        listaSaldo.removeAt(index);
        await LocalStorageService.salvarSaldos(listaSaldo);
      }

      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<List<Saldo>> carregarSaldos() async {
    try {
      List<Saldo> listaDeSaldo = await LocalStorageService.carregarSaldos();

      listaDeSaldo.sort((a, b) => a.dia.compareTo(b.dia));

      return listaDeSaldo;
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<bool> escutadorDeCriacao(DateTime dia, double valor) async {
    try {
      List<Saldo> listaSaldo = await LocalStorageService.carregarSaldos();

      bool existe = listaSaldo.any((element) => isSameDay(element.dia, dia));

      if (existe) {
        Saldo saldoAchado = listaSaldo.firstWhere(
          (element) => isSameDay(element.dia, dia),
        );
        saldoAchado.saldo = saldoAchado.saldo + valor;

        await LocalStorageService.salvarSaldos(listaSaldo);

        return true;
      } else {
        Saldo saldoNovo = Saldo(
          id: DateTime.now().millisecondsSinceEpoch,
          dia: dia,
          saldo: valor,
        );

        listaSaldo.add(saldoNovo);

        await LocalStorageService.salvarSaldos(listaSaldo);

        return true;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }
}
