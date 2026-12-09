import 'package:agendacliente/controle/saldoController.dart';
import 'package:agendacliente/modelo/classes/prejuizo.dart';
import 'package:agendacliente/modelo/local_storage_service.dart';

class Prejuizocontroller {
  static Future<List<Prejuizo>> carregarPrejuizos() async {
    try {
      List<Prejuizo> listaDePrejuizos =
          await LocalStorageService.carregarPrejuizos();

      listaDePrejuizos.sort((a, b) => a.dia.compareTo(b.dia));

      return listaDePrejuizos;
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<List<Prejuizo>> carregarPrejuizoEspecificos(
    DateTime dia,
  ) async {
    try {
      List<Prejuizo> lucroPrejuizo =
          await LocalStorageService.carregarPrejuizos();

      List<Prejuizo> prejuizoEspecifico = lucroPrejuizo.where((element) {
        return element.dia.year == dia.year &&
            element.dia.month == dia.month &&
            element.dia.day == dia.day;
      }).toList();

      prejuizoEspecifico.sort((a, b) => a.dia.compareTo(b.dia));

      return prejuizoEspecifico;
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<bool> salvarPrejuizo(
    DateTime dia,
    String nome,
    String? desc,
    double preco,
  ) async {
    try {
      List<Prejuizo> listaDePrejuizo =
          await LocalStorageService.carregarPrejuizos();

      Prejuizo novoPrejuizo = Prejuizo(
        id: DateTime.now().millisecondsSinceEpoch,
        dia: dia,
        nome: nome,
        descricao: desc,
        preco: preco,
      );

      bool resultado = await Saldocontroller.escutadorDeCriacao(
        DateTime(dia.year, dia.month, dia.day),
        (preco * (-1)),
      );

      if (resultado == false) {
        return false;
      }

      listaDePrejuizo.add(novoPrejuizo);

      await LocalStorageService.salvarPrejuizos(listaDePrejuizo);

      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<bool> apagarPrejuizo(int id) async {
    try {
      List<Prejuizo> listaPrejuizo =
          await LocalStorageService.carregarPrejuizos();

      Prejuizo prejuizo = listaPrejuizo.firstWhere(
        (element) => element.id == id,
      );

      listaPrejuizo.removeWhere((element) => element.id == id);

      await LocalStorageService.salvarPrejuizos(listaPrejuizo);

      bool resultado = await Saldocontroller.escutadorDeCriacao(
        prejuizo.dia,
        prejuizo.preco,
      );

      bool resultado2 = await Saldocontroller.escutadorDeApagador(prejuizo.dia);

      if (resultado == false || resultado2 == false) {
        print('erro aqui no apagarPrejuizo');
        return false;
      }

      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }
}
