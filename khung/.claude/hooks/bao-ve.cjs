#!/usr/bin/env node
// Hook PreToolUse: chan doc/ghi file bi mat va lenh pha huy o moi cap thu muc.
// Ma thoat 2 = chan thao tac va gui thong bao ve cho AI; 0 = cho phep.
'use strict';

let raw = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (chunk) => { raw += chunk; });
process.stdin.on('end', () => {
  try {
    const data = JSON.parse(raw || '{}');
    const tool = data.tool_name || (data.toolUse && data.toolUse.name) || '';
    const input = data.tool_input || (data.toolUse && data.toolUse.input) || {};

    const chan = (lyDo) => {
      process.stderr.write(`[quy-trinh-chuan] CHAN: ${lyDo}\n`);
      process.exit(2);
    };

    const laFileBiMat = (p) => {
      if (!p || typeof p !== 'string') return false;
      const norm = p.replace(/\\/g, '/').trim();
      const base = norm.split('/').pop() || '';
      if (/^\.env\.(example|sample|template)$/i.test(base)) return false;
      if (/^\.env(\..+)?$/i.test(base)) return true;
      if (/\.(pem|key|p12|pfx)$/i.test(base)) return true;
      if (/^id_(rsa|ed25519|ecdsa)$/i.test(base)) return true;
      return false;
    };

    if (['Read', 'Edit', 'Write', 'MultiEdit'].includes(tool)) {
      const p = input.file_path || input.path || '';
      if (laFileBiMat(p)) {
        chan(`Khong duoc ${tool} file bi mat '${p}'. Chi duoc doc .env.example.`);
      }
    }

    if (tool === 'Bash' || tool === 'PowerShell') {
      const cmd = String(input.command || '');
      // PowerShell: Remove-Item (va bi danh) vua -Recurse vua -Force trong cung mot lenh
      for (const doan of cmd.split(/[;\n|&]+/)) {
        if (/^\s*(Remove-Item|ri|rm|del|erase|rd|rmdir)\b/i.test(doan) && /\s-r(ecurse)?\b/i.test(doan) && /\s-f(orce)?\b/i.test(doan)) {
          chan('Khong duoc xoa de quy co -Force (Remove-Item -Recurse -Force).');
        }
      }
      if (/\bgit\s+([^\n;|&]*\s+)?push\b[^\n;|&]*(--force\b|-f\b)/i.test(cmd)) {
        chan('Khong duoc git push --force / -f.');
      }
      if (/\bgit\s+reset\s+--hard\b/i.test(cmd)) {
        chan('Khong duoc git reset --hard khi chua co nguoi xac nhan.');
      }
      if (/\bgit\s+commit\b[^\n;|&]*(--no-verify\b|\s-n(\s|$))/i.test(cmd)) {
        chan('Khong duoc bo qua hook kiem tra (--no-verify / -n).');
      }
      if (/\brm\s+-(rf|fr|r\s+-f|f\s+-r)\b/i.test(cmd)) {
        chan('Khong duoc chay rm -rf.');
      }
      if (/\b(cat|type|Get-Content|gc|head|tail|more|less|grep|egrep|rg|sed|awk|strings|xxd|base64|Select-String|sls|findstr|cp|Copy-Item|source)\b[^\n;|&]*(^|[\s"'/\\])\.env(\.(?!example|sample|template)[A-Za-z0-9_.-]+)?(\s|["']|$)/i.test(cmd)) {
        chan('Khong duoc doc noi dung file .env qua shell.');
      }
    }

    process.exit(0);
  } catch (_) {
    process.exit(0);
  }
});

