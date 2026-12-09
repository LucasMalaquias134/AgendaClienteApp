import 'package:flutter/material.dart';

class corAjuda {
  static Color corDeFundoPrincipal = Color.fromARGB(255, 36, 23, 76);
  static Color corDeFundo2 = Color.fromARGB(255, 19, 13, 38);
  static Color corDeFundo3 = Color.fromARGB(255, 48, 36, 90);
  static Color corDeFundo4 = Color.fromARGB(255, 38, 31, 67);
  static Color corDeFundo5 = Color.fromARGB(255, 70, 51, 145);
  static Color corDeTexto = Color.fromARGB(255, 255, 255, 255);
  static Color corDeBotao = Color.fromARGB(255, 0, 106, 245);

  static Color corDeFundoPrincipalBBB = Color.fromARGB(255, 230, 229, 232);
  static Color corDeFundo2BBB = Color.fromARGB(255, 255, 255, 255);
  static Color corDeFundo3BBB = Color.fromARGB(255, 255, 255, 255);
  static Color corDeFundo4BBB = Color.fromARGB(255, 230, 224, 255);
  static Color corDeFundo5BBB = Color.fromARGB(255, 230, 224, 255);
  static Color corDeTextoBBB = Color.fromARGB(255, 0, 0, 0);
  static Color corDeBotaoBBB = Color.fromARGB(255, 0, 106, 245);

  static Map<String, Color> getMetod(int valor) {
    switch (valor) {
      case 1:
        return {
          'corDeFundoPrincipal': corDeFundoPrincipal,
          'corDeFundo2': corDeFundo2,
          'corDeFundo3': corDeFundo3,
          'corDeFundo4': corDeFundo4,
          'corDeFundo5': corDeFundo5,
          'corDeTexto': corDeTexto,
          'corDeBotao': corDeBotao,
        };
      case 2:
        return {
          'corDeFundoPrincipal': corDeFundoPrincipalBBB,
          'corDeFundo2': corDeFundo2BBB,
          'corDeFundo3': corDeFundo3BBB,
          'corDeFundo4': corDeFundo4BBB,
          'corDeFundo5': corDeFundo5BBB,
          'corDeTexto': corDeTextoBBB,
          'corDeBotao': corDeBotaoBBB,
        };
      default:
        return {
          'corDeFundoPrincipal': corDeFundoPrincipal,
          'corDeFundo2': corDeFundo2,
          'corDeTexto': corDeTexto,
          'corDeBotao': corDeBotao,
        };
    }
  }

  // static List<Color> setmetod(){

  // }
}
