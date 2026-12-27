import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:task_manager/blocs/agent/agent_bloc.dart';
import 'package:task_manager/blocs/settings/settings_bloc.dart';
import 'package:task_manager/models/settings/settings.dart';
import 'package:task_manager/utils/theme/app_colors.dart';
import 'package:task_manager/utils/theme/app_theme.dart';
import 'package:task_manager/widgets/app_dialog.dart';
import 'package:task_manager/widgets/section_page.dart';
import 'package:task_manager/widgets/select_field.dart';

/// Turns access for AI agents on, and shows how to connect one.
class AgentAccess extends StatefulWidget {
  const AgentAccess({super.key});

  @override
  State<AgentAccess> createState() => _AgentAccessState();
}

class _AgentAccessState extends State<AgentAccess> {
  _Client _client = _Client.claude;

  Future<void> _renew() async {
    final SettingsBloc bloc = context.read<SettingsBloc>();
    final bool sure = await confirm(
      context,
      title: 'Make a new secret?',
      message:
          'Agents that are connected now lose access until you connect them '
          'again.',
      action: 'Make a new secret',
    );
    if (sure) {
      bloc.add(const SettingsAgentAccessChanged(enabled: true, renew: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Settings? settings = context.select(
      (SettingsBloc b) => b.state.settings,
    );
    final AgentState agent = context.watch<AgentBloc>().state;
    final bool on = settings?.agentAccess ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RowCard(
          children: [
            MergeSemantics(
              child: ActionRow(
                title: 'Let agents connect',
                note:
                    'Claude Code, Codex, Gemini CLI, OpenCode, VS Code, Cursor '
                    'and others that support MCP over HTTP.',
                button: Switch(
                  value: on,
                  onChanged: settings == null
                      ? null
                      : (v) => context.read<SettingsBloc>().add(
                          SettingsAgentAccessChanged(enabled: v),
                        ),
                ),
              ),
            ),
          ],
        ),
        if (on && agent.error != null) ...[
          const SizedBox(height: 12),
          Text(agent.error!, style: TextStyle(color: context.colors.danger)),
        ],
        if (on)
          if ((agent.url, settings?.agentToken) case (
            final url?,
            final token?,
          )) ...[
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 320,
                child: SelectField<_Client>(
                  label: 'Connect',
                  value: _client,
                  options: [
                    for (final c in _Client.values)
                      (value: c, label: c.label, icon: null),
                  ],
                  onChanged: (c) => setState(() => _client = c),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${_client.where} The app must be open while the agent works.',
              style: context.text.bodySmall,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colors.sunken,
                border: Border.all(color: context.colors.border),
                borderRadius: BorderRadius.circular(AppTheme.radius),
              ),
              // The secret stays hidden, for screenshots and shared screens.
              child: Text(
                _client.setup(url, '••••••••'),
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.text,
                  fontFamily: 'monospace',
                  fontFamilyFallback: const ['Menlo', 'Consolas'],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.copy, size: 18),
                  label: Text(_client.isCommand ? 'Copy command' : 'Copy'),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: _client.setup(url, token)),
                    );
                    if (context.mounted) {
                      showMessage(context, 'Copied, including the secret');
                    }
                  },
                ),
                OutlinedButton(
                  onPressed: _renew,
                  child: const Text('New secret'),
                ),
              ],
            ),
          ],
      ],
    );
  }
}

/// Agents, and how each one is told about an HTTP MCP server.
enum _Client {
  claude('Claude Code'),
  codex('Codex'),
  gemini('Gemini CLI'),
  opencode('OpenCode'),
  vscode('VS Code (Copilot)'),
  cursor('Cursor'),
  other('Another agent');

  const _Client(this.label);
  final String label;

  bool get isCommand => switch (this) {
    claude || gemini || opencode || vscode => true,
    codex || cursor || other => false,
  };

  String get where => switch (this) {
    codex => 'Add this to the file ~/.codex/config.toml.',
    cursor => 'Add this to the file ~/.cursor/mcp.json.',
    other =>
      'Any agent that supports MCP over HTTP can connect. Most take this '
          'form; the address and the header are what matters.',
    claude || gemini || opencode || vscode => 'Run this once in a terminal.',
  };

  String setup(String url, String token) {
    final header = 'Authorization: Bearer $token';
    final Map<String, Object> server = {
      'url': url,
      'headers': {'Authorization': 'Bearer $token'},
    };
    return switch (this) {
      claude =>
        'claude mcp add --scope user --transport http task-manager $url '
            '--header "$header"',
      gemini =>
        'gemini mcp add task-manager $url --scope user --transport http '
            '--header "$header"',
      opencode =>
        'opencode mcp add --global task-manager --url $url '
            '--header "Authorization=Bearer $token"',
      vscode =>
        "code --add-mcp '${jsonEncode({'name': 'task-manager', 'type': 'http', ...server})}'",
      codex =>
        '[mcp_servers.task-manager]\n'
            'url = "$url"\n'
            'http_headers = { Authorization = "Bearer $token" }',
      cursor || other => const JsonEncoder.withIndent('  ').convert({
        'mcpServers': {'task-manager': server},
      }),
    };
  }
}
