@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:html_editor_enhanced/utils/extensions/string_link_extension.dart';
import 'package:html_editor_enhanced/utils/javascript_utils.dart';
import 'package:web/web.dart' as web;

void _runScript(String source) {
  final script = web.document.createElement('script') as web.HTMLScriptElement
    ..text = source;
  web.document.body!.append(script);
  script.remove();
}

/// Installs the guard on a stub Summernote editor, calls `createLink` with
/// each of [urls] and returns the URLs that reached the original method.
List<String> _createLinks(List<String> urls) {
  _runScript(r'''
    (function() {
      window.createdUrls = [];
      const editor = {
        createLink: function(linkInfo) { window.createdUrls.push(linkInfo.url); }
      };
      window.$ = function() {
        return { data: function() { return { modules: { editor: editor } }; } };
      };
    })();
  ''');
  _runScript(JavascriptUtils.jsRejectDangerousLinkSchemes);
  _runScript('''
    (function() {
      const editor = window.\$().data().modules.editor;
      ${jsonEncode(urls)}.forEach(function(url) { editor.createLink({ url: url }); });
    })();
  ''');
  final created = globalContext['createdUrls'] as JSArray<JSString>;
  return created.toDart.map((url) => url.toDart).toList();
}

/// Runs `insertImageWithSafeSignature` on a stub editor and returns the
/// Summernote commands it issued.
List<String> _insertImage({
  required String browserName,
  required bool editorHasBeenFocused,
  bool rangeInSignatureButton = false,
  bool withSignature = true,
  bool withEditableBody = true,
  String beforeInsertScript = '',
}) {
  _runScript(r'''
    (function() {
      window.summernoteCommands = [];
      window.$ = function() {
        return { summernote: function(command) { window.summernoteCommands.push(command); } };
      };
    })();
  ''');
  _runScript(JavascriptUtils.jsHandleInsertImageWithSafeSignature);
  _runScript('''
    window.getBrowserName = function() { return '$browserName'; };
    window.editorHasBeenFocused = $editorHasBeenFocused;
  ''');
  final editor = web.document.createElement('div')
    ..className = withEditableBody ? 'note-editable' : 'note-editing-area'
    ..innerHTML = (withSignature
            ? '<p>Body</p><div class="tmail-signature">'
                '<div class="tmail-signature-button">Signature</div></div>'
            : '<p>Body</p><div class="tmail-signature-button">Signature</div>')
        .toJS;
  web.document.body!.append(editor);
  addTearDown(() => editor.remove());
  final selection = web.window.getSelection()!..removeAllRanges();
  final anchor = rangeInSignatureButton
      ? editor.querySelector('.tmail-signature-button')!
      : editor.querySelector('p')!;
  selection.selectAllChildren(anchor);
  addTearDown(() => selection.removeAllRanges());

  _runScript(beforeInsertScript);
  _runScript('insertImageWithSafeSignature(\'<img src="cid:image">\');');
  final commands = globalContext['summernoteCommands'] as JSArray<JSString>;
  return commands.toDart.map((command) => command.toDart).toList();
}

String _editorHtml() =>
    web.document.querySelector('.note-editable')!.innerHTML.toString();

void main() {
  group('JavascriptUtils → jsRejectDangerousLinkSchemes', () {
    test('drops every dangerous scheme', () {
      final urls = [
        for (final scheme in dangerousLinkSchemes) '$scheme:alert(1)',
      ];

      expect(_createLinks(urls), isEmpty);
    });

    test('drops schemes hidden by case, tab, newline or leading controls', () {
      expect(
        _createLinks([
          'JavaScript:alert(1)',
          'java\tscript:alert(1)',
          'java\r\nscript:alert(1)',
          '\u0001javascript:alert(1)',
          ' data:text/html,<script>alert(1)</script>',
          'javascript://%0aalert(1)',
        ]),
        isEmpty,
      );
    });

    test('passes other links to createLink unchanged', () {
      const urls = [
        'https://example.com',
        'mailto:user@example.com',
        'example.com',
        '/relative/path',
        '#anchor',
        'custom-app:open',
      ];

      expect(_createLinks(urls), urls);
    });
  });

  group('JavascriptUtils → jsHandleInsertImageWithSafeSignature', () {
    test(
      'notifies a change after inserting before the signature from its button',
      () {
        final commands = _insertImage(
          browserName: 'Chrome',
          editorHasBeenFocused: true,
          rangeInSignatureButton: true,
        );

        expect(commands, ['editor.afterCommand']);
        expect(
          _editorHtml(),
          startsWith(
            '<p>Body</p><div><img src="cid:image"></div><div class="tmail-signature">',
          ),
        );
      },
    );

    for (final browserName in ['Safari', 'Firefox']) {
      test(
        'notifies a change after inserting into a never focused editor on $browserName',
        () {
          final commands = _insertImage(
            browserName: browserName,
            editorHasBeenFocused: false,
          );

          expect(commands, ['editor.afterCommand']);
          expect(
            _editorHtml(),
            contains(
              '<div><img src="cid:image"></div><div class="tmail-signature">',
            ),
          );
        },
      );
    }

    test(
      'notifies a change after appending from the button of a body without signature',
      () {
        final commands = _insertImage(
          browserName: 'Chrome',
          editorHasBeenFocused: true,
          rangeInSignatureButton: true,
          withSignature: false,
        );

        expect(commands, ['editor.afterCommand']);
        expect(_editorHtml(), endsWith('<div><img src="cid:image"></div>'));
      },
    );

    test(
      'notifies a change after appending into a never focused editor without signature',
      () {
        final commands = _insertImage(
          browserName: 'Safari',
          editorHasBeenFocused: false,
          withSignature: false,
        );

        expect(commands, ['editor.afterCommand']);
        expect(_editorHtml(), endsWith('<div><img src="cid:image"></div>'));
      },
    );

    test('pastes through Summernote when the editable body is missing', () {
      final commands = _insertImage(
        browserName: 'Safari',
        editorHasBeenFocused: false,
        withEditableBody: false,
      );

      expect(commands, ['pasteHTML']);
    });

    test('pastes through Summernote when the selection cannot be read', () {
      _runScript('window.nativeGetSelection = window.getSelection;');
      addTearDown(
        () => _runScript('window.getSelection = window.nativeGetSelection;'),
      );
      final commands = _insertImage(
        browserName: 'Chrome',
        editorHasBeenFocused: true,
        rangeInSignatureButton: true,
        beforeInsertScript:
            "window.getSelection = function() { throw new Error('denied'); };",
      );

      expect(commands, ['pasteHTML']);
    });

    test('pastes through Summernote when nothing is selected', () {
      final commands = _insertImage(
        browserName: 'Chrome',
        editorHasBeenFocused: true,
        beforeInsertScript: 'window.getSelection().removeAllRanges();',
      );

      expect(commands, ['pasteHTML']);
    });

    test('leaves the change to pasteHTML in a focused editor', () {
      final commands = _insertImage(
        browserName: 'Safari',
        editorHasBeenFocused: true,
      );

      expect(commands, ['pasteHTML']);
    });

    test(
      'leaves the change to pasteHTML in a never focused editor on Chrome',
      () {
        final commands = _insertImage(
          browserName: 'Chrome',
          editorHasBeenFocused: false,
        );

        expect(commands, ['pasteHTML']);
      },
    );
  });
}
