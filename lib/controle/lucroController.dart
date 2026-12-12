import 'package:agendacliente/controle/saldoController.dart';
import 'package:agendacliente/modelo/classes/lucro.dart';
import 'package:agendacliente/modelo/local_storage_service.dart';

class Lucrocontroller {
  static Future<List<Lucro>> carregarLucros() async {
    try {
      List<Lucro> listaDeLucro = await LocalStorageService.carregarLucros();

      listaDeLucro.sort((a, b) => a.dia.compareTo(b.dia));

      return listaDeLucro;
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<List<Lucro>> carregarLucrosEspecificos(DateTime dia) async {
    try {
      List<Lucro> lucroLista = await LocalStorageService.carregarLucros();

      List<Lucro> lucrosEspecifico = lucroLista.where((element) {
        return element.dia.year == dia.year &&
            element.dia.month == dia.month &&
            element.dia.day == dia.day;
      }).toList();

      lucrosEspecifico.sort((a, b) => a.dia.compareTo(b.dia));

      return lucrosEspecifico;
    } catch (e) {
      print(e);
      return [];
    }
  }

  static Future<bool> salvarLucro(
    DateTime dia,
    String nome,
    String? desc,
    double preco,
    bool? eCriadoPorCobranca,
  ) async {
    try {
      List<Lucro> listaDeLucro = await LocalStorageService.carregarLucros();

      Lucro novoLucro = Lucro(
        id: DateTime.now().millisecondsSinceEpoch,
        dia: dia,
        nome: nome,
        descricao: desc,
        preco: preco,
        criadoPorCobranca: eCriadoPorCobranca,
      );

      bool resultado = await Saldocontroller.escutadorDeCriacao(
        DateTime(dia.year, dia.month, dia.day),
        preco,
      );

      if (resultado == false) {
        return false;
      }

      listaDeLucro.add(novoLucro);

      await LocalStorageService.salvarLucros(listaDeLucro);

      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  static Future<bool> apagarLucro(int id) async {
    try {
      List<Lucro> listaLucro = await LocalStorageService.carregarLucros();

      Lucro lucro = listaLucro.firstWhere((element) => element.id == id);

      listaLucro.removeWhere((element) => element.id == id);

      await LocalStorageService.salvarLucros(listaLucro);

      bool resultado = await Saldocontroller.escutadorDeCriacao(
        lucro.dia,
        (lucro.preco * (-1)),
      );

      bool resultado2 = await Saldocontroller.escutadorDeApagador(lucro.dia);

      if (resultado == false || resultado2 == false) {
        print('erro aqui no apagarLucro');
        return false;
      }

      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }
}
