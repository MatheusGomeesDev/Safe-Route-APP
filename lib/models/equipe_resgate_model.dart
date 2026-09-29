import 'usuario_model.dart';

class EquipeResgateModel {
  final int idEquipe;
  final int? idUsuarioLider;
  final String? nomeUsuarioLider;
  final String identificacaoEquipe;
  final List<UsuarioModel>? membros;

  EquipeResgateModel({
    required this.idEquipe,
    this.idUsuarioLider,
    this.nomeUsuarioLider,
    required this.identificacaoEquipe,
    this.membros,
  });

  factory EquipeResgateModel.fromJson(Map<String, dynamic> json) {
    return EquipeResgateModel(
      idEquipe: json['idEquipe'] ?? 0,
      idUsuarioLider: json['idUsuarioLider'],
      nomeUsuarioLider: json['nomeUsuarioLider'],
      identificacaoEquipe: json['identificacaoEquipe'] ?? '',
      membros: json['membros'] != null
          ? (json['membros'] as List).map((m) => UsuarioModel.fromJson(m)).toList()
          : null,
    );
  }
}
