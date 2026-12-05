import 'package:material_ui/material_ui.dart';

import '../state/update_controller.dart';
import '../theme/tokens.dart';
import 'kit.dart';

/// 更新弹层：检查 → 发现新版本 → 下载（显示线路与速度）→ 安装。
Future<void> showUpdateSheet(BuildContext context, UpdateController c) {
  return showSheet<void>(context, _UpdateSheet(controller: c));
}

class _UpdateSheet extends StatelessWidget {
  const _UpdateSheet({required this.controller});

  final UpdateController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final c = controller;
        final release = c.release;
        final hasUpdate =
            c.phase == UpdatePhase.available ||
            c.phase == UpdatePhase.downloading ||
            c.phase == UpdatePhase.verifying ||
            c.phase == UpdatePhase.readyToInstall ||
            c.phase == UpdatePhase.needPermission ||
            c.phase == UpdatePhase.installing;

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetHeader(
                title: hasUpdate ? '发现新版本 v${release?.version ?? ''}' : '检查更新',
              ),
              const SizedBox(height: 16),
              if (c.phase == UpdatePhase.checking) const _Busy(text: '正在检查更新…'),
              if (c.phase == UpdatePhase.upToDate) ...[
                const _Busy(text: '已是最新版本', done: true),
                const SizedBox(height: 12),
                Text(
                  '当前版本 v${c.currentVersionName}',
                  textAlign: TextAlign.center,
                  style: T.sans(C.tXs, c: C.muted),
                ),
              ],
              if (c.phase == UpdatePhase.available) ...[
                _Note(text: _bodyText(release?.body)),
                const SizedBox(height: 14),
                _meta('当前版本', 'v${c.currentVersionName}'),
                _meta('最新版本', 'v${release?.version ?? ''}'),
                _meta('安装包', _sizeText(c.asset?.size ?? 0)),
                const SizedBox(height: 16),
                BigButton(
                  label: '下载并安装',
                  icon: 'download',
                  onTap: () => c.download(),
                ),
              ],
              if (c.phase == UpdatePhase.downloading) ...[
                const _Busy(text: '正在下载安装包…'),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(C.rFull),
                  child: LinearProgressIndicator(
                    value: c.progress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE7DBC8),
                    valueColor: const AlwaysStoppedAnimation(C.accent),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${(c.progress * 100).toStringAsFixed(0)}%',
                        style: T.sans(C.tXs, c: C.muted)),
                    Text(
                      '${_sizeText(c.downloadedBytes)} / ${_sizeText(c.downloadTotalBytes)}'
                      '${c.downloadSourceName.isEmpty ? '' : ' · ${c.downloadSourceName}'}',
                      style: T.sans(C.tXs, c: C.muted),
                    ),
                  ],
                ),
                if (c.downloadSpeed > 0) ...[
                  const SizedBox(height: 4),
                  Text('${_sizeText(c.downloadSpeed.round())}/s',
                      textAlign: TextAlign.right, style: T.sans(C.tXs, c: C.faint)),
                ],
              ],
              if (c.phase == UpdatePhase.verifying) const _Busy(text: '正在校验安装包…'),
              if (c.phase == UpdatePhase.readyToInstall) ...[
                const _Busy(text: '安装包已就绪', done: true),
                const SizedBox(height: 8),
                Text(
                  '点击下面的按钮会打开系统安装界面，按提示完成安装即可。',
                  textAlign: TextAlign.center,
                  style: T.sans(C.tXs, c: C.muted).copyWith(height: 1.6),
                ),
                const SizedBox(height: 16),
                BigButton(label: '立即安装', icon: 'download', onTap: () => c.install()),
              ],
              if (c.phase == UpdatePhase.needPermission) ...[
                const _Busy(text: '需要允许安装未知应用', done: true),
                const SizedBox(height: 8),
                Text(
                  '系统要求先允许 Pennywise 安装应用。打开设置后找到「安装未知应用」，允许本应用即可。',
                  textAlign: TextAlign.center,
                  style: T.sans(C.tXs, c: C.muted).copyWith(height: 1.6),
                ),
                const SizedBox(height: 16),
                BigButton(label: '去设置里允许', icon: 'settings', onTap: () => c.openInstallSettings()),
                const SizedBox(height: 10),
                DashButton(label: '我已允许，继续安装', onTap: () => c.install()),
              ],
              if (c.phase == UpdatePhase.installing) const _Busy(text: '正在打开安装界面…'),
              if (c.phase == UpdatePhase.error) ...[
                _Note(text: c.errorMessage ?? '检查更新失败，请稍后重试', error: true),
                const SizedBox(height: 16),
                BigButton(label: '重试', icon: 'refresh', onTap: () => c.check()),
              ],
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  static String _bodyText(String? body) {
    final text = (body ?? '').trim();
    if (text.isEmpty) return '这个版本带来了一些改进和问题修复。';
    // Release 说明是 Markdown，这里只做最朴素的展示：去掉标题井号
    return text
        .split('\n')
        .map((line) => line.replaceFirst(RegExp(r'^#+\s*'), '').trimRight())
        .take(12)
        .join('\n')
        .trim();
  }

  static String _sizeText(int bytes) {
    if (bytes <= 0) return '未知大小';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  static Widget _meta(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: T.sans(C.tXs, c: C.muted)),
            Text(v, style: T.numS(C.tXs, w: FontWeight.w500, c: C.text)),
          ],
        ),
      );
}

class _Busy extends StatelessWidget {
  const _Busy({required this.text, this.done = false});

  final String text;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!done) ...[
          const SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(strokeWidth: 2, color: C.accent),
          ),
          const SizedBox(width: 8),
        ],
        Text(text, style: T.sans(C.tSm, c: done ? C.text : C.muted)),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: error ? const Color(0x1AC0392B) : const Color(0x14000000),
        borderRadius: BorderRadius.circular(C.rMd),
      ),
      child: Text(
        text,
        style: T.sans(C.tXs, c: error ? C.over : C.muted).copyWith(height: 1.65),
      ),
    );
  }
}
