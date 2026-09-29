import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/atividade_provider.dart';

class PrepararAtividadeScreen extends StatefulWidget {
  const PrepararAtividadeScreen({super.key});

  @override
  State<PrepararAtividadeScreen> createState() => _PrepararAtividadeScreenState();
}

class _PrepararAtividadeScreenState extends State<PrepararAtividadeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _trilhaController = TextEditingController();
  final _participantesController = TextEditingController(text: '1');
  final _idadesMenoresController = TextEditingController();

  DateTime _horarioInicio = DateTime.now();
  DateTime _previsaoRetorno = DateTime.now().plusHours(4);
  bool _possuiAcampamento = false;
  bool _presencaMenores = false;

  Map<String, dynamic>? _tempoMedioInfo;
  bool _consultandoTempo = false;

  @override
  void dispose() {
    _trilhaController.dispose();
    _participantesController.dispose();
    _idadesMenoresController.dispose();
    super.dispose();
  }

  Future<void> _consultarTempoMedio(String trilha) async {
    if (trilha.trim().length < 3) {
      setState(() => _tempoMedioInfo = null);
      return;
    }

    setState(() => _consultandoTempo = true);
    final res = await context.read<AtividadeProvider>().consultarTempoMedio(trilha.trim());
    setState(() {
      _tempoMedioInfo = res;
      _consultandoTempo = false;
    });
  }

  Future<void> _salvarAtividade() async {
    if (!_formKey.currentState!.validate()) return;

    final ativProvider = context.read<AtividadeProvider>();
    final sucesso = await ativProvider.prepararAtividade(
      trilhaRegiao: _trilhaController.text,
      horarioInicio: _horarioInicio,
      previsaoRetorno: _previsaoRetorno,
      possuiAcampamento: _possuiAcampamento,
      quantidadeParticipantes: int.tryParse(_participantesController.text) ?? 1,
      presencaMenores: _presencaMenores,
      idadesMenores: _presencaMenores ? _idadesMenoresController.text : null,
    );

    if (sucesso && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Atividade preparada com sucesso! Dados salvos para uso offline.'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted && ativProvider.erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ativProvider.erro!),
          backgroundColor: AppTheme.sosRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ativ = context.watch<AtividadeProvider>();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparar Atividade'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Informações do Percurso',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _trilhaController,
                decoration: const InputDecoration(
                  labelText: 'Nome da Trilha ou Região *',
                  prefixIcon: Icon(Icons.terrain, color: AppTheme.primaryGreen),
                  hintText: 'Ex: Morro do Anhangava',
                ),
                onChanged: (val) {
                  _consultarTempoMedio(val);
                },
                validator: (val) => val == null || val.trim().isEmpty ? 'Informe o nome da trilha' : null,
              ),

              // Exibição de Tempo Médio Histórico (RF18, RN09, CT10, CT11)
              if (_consultandoTempo)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(color: AppTheme.primaryGreen),
                )
              else if (_tempoMedioInfo != null && _tempoMedioInfo!['dadosSuficientes'] == true) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.lightGreen,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.accentGreen),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppTheme.primaryDark),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tempo médio histórico nesta trilha: ${_tempoMedioInfo!["tempoMedioFormatado"]} (Referência de ${_tempoMedioInfo!["quantidadeAtividadesConcluidas"]} trilhas).',
                          style: const TextStyle(fontSize: 13, color: AppTheme.primaryDark, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),
              const Text(
                'Horários e Previsão',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.access_time, color: AppTheme.primaryGreen),
                title: const Text('Horário de Início'),
                subtitle: Text(dateFormat.format(_horarioInicio)),
                trailing: const Icon(Icons.edit_calendar),
                onTap: () async {
                  final data = await showDatePicker(
                    context: context,
                    initialDate: _horarioInicio,
                    firstDate: DateTime.now().subtract(const Duration(days: 1)),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (data != null && mounted) {
                    final hora = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_horarioInicio),
                    );
                    if (hora != null) {
                      setState(() {
                        _horarioInicio = DateTime(data.year, data.month, data.day, hora.hour, hora.minute);
                      });
                    }
                  }
                },
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.timer_outlined, color: AppTheme.primaryGreen),
                title: const Text('Previsão de Retorno'),
                subtitle: Text(dateFormat.format(_previsaoRetorno)),
                trailing: const Icon(Icons.edit_calendar),
                onTap: () async {
                  final data = await showDatePicker(
                    context: context,
                    initialDate: _previsaoRetorno,
                    firstDate: _horarioInicio,
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (data != null && mounted) {
                    final hora = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_previsaoRetorno),
                    );
                    if (hora != null) {
                      setState(() {
                        _previsaoRetorno = DateTime(data.year, data.month, data.day, hora.hour, hora.minute);
                      });
                    }
                  }
                },
              ),

              const SizedBox(height: 20),
              const Text(
                'Participantes e Logística',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _participantesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantidade de Participantes',
                  prefixIcon: Icon(Icons.group_outlined, color: AppTheme.primaryGreen),
                ),
                validator: (val) => val == null || int.tryParse(val) == null || int.parse(val) < 1
                    ? 'Mínimo de 1 participante'
                    : null,
              ),

              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Haverá Acampamento?'),
                value: _possuiAcampamento,
                onChanged: (val) => setState(() => _possuiAcampamento = val),
              ),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Presença de Menores de Idade?'),
                value: _presencaMenores,
                onChanged: (val) => setState(() => _presencaMenores = val),
              ),

              if (_presencaMenores) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _idadesMenoresController,
                  decoration: const InputDecoration(
                    labelText: 'Idades dos Menores (ex: 10, 14 anos)',
                    prefixIcon: Icon(Icons.child_care, color: AppTheme.primaryGreen),
                  ),
                ),
              ],

              const SizedBox(height: 28),
              ElevatedButton.icon(
                icon: const Icon(Icons.cloud_download_outlined),
                label: ativ.carregando
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('SALVAR E BAIXAR MAPA OFFLINE'),
                onPressed: ativ.carregando ? null : _salvarAtividade,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension DateTimeExtension on DateTime {
  DateTime plusHours(int hours) => add(Duration(hours: hours));
}
