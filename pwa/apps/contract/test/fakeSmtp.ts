import { appendFileSync } from 'node:fs';
import { createServer, type Server } from 'node:net';

/**
 * Minimal plain-text SMTP server for the contract tests (the Go server runs
 * with SMTP_TLS=none). Every accepted message is appended to `file` as one
 * JSON line: { to: string[], raw: string }.
 */
export function startFakeSmtp(file: string): Promise<{ port: number; server: Server }> {
  const server = createServer((socket) => {
    socket.setEncoding('utf8');
    let buf = '';
    let data = false;
    let body = '';
    let rcpts: string[] = [];
    const say = (s: string) => socket.write(`${s}\r\n`);
    say('220 fake ESMTP');
    socket.on('error', () => {});
    socket.on('data', (chunk: string) => {
      buf += chunk;
      let i: number;
      while ((i = buf.indexOf('\r\n')) >= 0) {
        const line = buf.slice(0, i);
        buf = buf.slice(i + 2);
        if (data) {
          if (line === '.') {
            data = false;
            appendFileSync(file, `${JSON.stringify({ to: rcpts, raw: body })}\n`);
            body = '';
            rcpts = [];
            say('250 queued');
          } else {
            body += `${line.startsWith('..') ? line.slice(1) : line}\r\n`;
          }
          continue;
        }
        const cmd = line.slice(0, 4).toUpperCase();
        if (cmd === 'EHLO' || cmd === 'HELO') say('250 fake');
        else if (cmd === 'MAIL') say('250 ok');
        else if (cmd === 'RCPT') {
          rcpts.push(/<([^>]*)>/.exec(line)?.[1] ?? '');
          say('250 ok');
        } else if (cmd === 'DATA') {
          data = true;
          say('354 go');
        } else if (cmd === 'QUIT') {
          say('221 bye');
          socket.end();
        } else say('250 ok');
      }
    });
  });
  return new Promise((resolve, reject) => {
    server.on('error', reject);
    server.listen(0, '127.0.0.1', () => resolve({ port: (server.address() as { port: number }).port, server }));
  });
}
