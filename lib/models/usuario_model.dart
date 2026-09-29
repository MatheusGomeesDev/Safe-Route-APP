class UsuarioModel {
  final int idUsuario;
  final String nome;
  final String emailLogin;
  final String? perfil;
  final String? cidade;
  final String? estado;
  final String? endereco;

  UsuarioModel({
    required this.idUsuario,
    required this.nome,
    required this.emailLogin,
    this.perfil,
    this.cidade,
    this.estado,
    this.endereco,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    return UsuarioModel(
      idUsuario: json['idUsuario'] ?? 0,
      nome: json['nome'] ?? '',
      emailLogin: json['emailLogin'] ?? '',
      perfil: json['nomePerfil'] ?? json['perfil'],
      cidade: json['cidade'],
      estado: json['estado'],
      endereco: json['endereco'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idUsuario': idUsuario,
      'nome': nome,
      'emailLogin': emailLogin,
      'nomePerfil': perfil,
      'cidade': cidade,
      'estado': estado,
      'endereco': endereco,
    };
  }
}
