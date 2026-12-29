import { createAppHeader } from './appHost';

/**
 * Safe recursive-descent arithmetic evaluator (zero `eval` / `Function`).
 */
function evaluateArithmetic(raw: string): number {
  const expr = raw
    .replaceAll('×', '*')
    .replaceAll('÷', '/')
    .replaceAll('−', '-')
    .replace(/\s+/g, '');

  let pos = 0;

  const parseExpression = (): number => {
    let val = parseTerm();
    while (pos < expr.length && (expr[pos] === '+' || expr[pos] === '-')) {
      const op = expr[pos++];
      const rhs = parseTerm();
      val = op === '+' ? val + rhs : val - rhs;
    }
    return val;
  };

  const parseTerm = (): number => {
    let val = parseFactor();
    while (pos < expr.length && (expr[pos] === '*' || expr[pos] === '/')) {
      const op = expr[pos++];
      const rhs = parseFactor();
      val = op === '*' ? val * rhs : val / rhs;
    }
    return val;
  };

  const parseFactor = (): number => {
    if (expr[pos] === '+') {
      pos++;
      return parseFactor();
    }
    if (expr[pos] === '-') {
      pos++;
      return -parseFactor();
    }
    if (expr[pos] === '(') {
      pos++;
      const inner = parseExpression();
      if (expr[pos] !== ')') throw new Error('Unmatched (');
      pos++;
      return inner;
    }
    const start = pos;
    let seenDot = false;
    while (
      pos < expr.length &&
      ((expr[pos] >= '0' && expr[pos] <= '9') ||
        (expr[pos] === '.' && !seenDot))
    ) {
      if (expr[pos] === '.') seenDot = true;
      pos++;
    }
    if (start === pos) throw new Error('Unexpected token');
    return Number(expr.slice(start, pos));
  };

  const result = parseExpression();
  if (pos !== expr.length) throw new Error('Trailing input');
  return result;
}

const ROWS: readonly (readonly string[])[] = [
  ['AC', '⌫', '%', '÷'],
  ['7', '8', '9', '×'],
  ['4', '5', '6', '−'],
  ['1', '2', '3', '+'],
  ['0', '.', '='],
];

const OPERATORS = new Set(['÷', '×', '−', '+', '=']);
const UTILITIES = new Set(['AC', '⌫', '%']);

export function mountCalculatorApp(root: HTMLElement): () => void {
  const wrap = document.createElement('div');
  wrap.className = 'app-screen app-screen--oled';

  wrap.append(
    createAppHeader({
      title: 'Calculator',
      accentColor: 'var(--apple-orange)',
    }),
  );

  let expression = '';
  let display = '0';
  let justEvaluated = false;

  const body = document.createElement('div');
  body.className = 'calc-body';
  body.innerHTML = `
    <div class="calc-inner">
      <div class="calc-display-area">
        <div class="calc-expr" data-calc-expr></div>
        <div class="calc-value" data-calc-val>0</div>
      </div>
      <div class="calc-grid">
        ${ROWS.map(
          (row) =>
            `<div class="calc-row">${row
              .map((key) => {
                const cls = [
                  'calc-key',
                  OPERATORS.has(key)
                    ? 'calc-key--op'
                    : UTILITIES.has(key)
                      ? 'calc-key--util'
                      : 'calc-key--num',
                  key === '0' ? 'calc-key--zero' : '',
                ]
                  .filter(Boolean)
                  .join(' ');
                return `<button type="button" class="${cls}" data-key="${key}">${key}</button>`;
              })
              .join('')}</div>`,
        ).join('')}
      </div>
    </div>
  `;

  const exprEl = body.querySelector<HTMLElement>('[data-calc-expr]')!;
  const valEl = body.querySelector<HTMLElement>('[data-calc-val]')!;

  const syncDisplay = (): void => {
    exprEl.textContent = justEvaluated ? expression : '';
    valEl.textContent = display;
    const len = display.length;
    valEl.style.fontSize =
      len > 11 ? '38px' : len > 8 ? '50px' : len > 6 ? '60px' : '72px';
  };

  const evaluate = (): void => {
    if (!expression) return;
    try {
      const result = evaluateArithmetic(expression);
      if (!Number.isFinite(result)) {
        display = 'Error';
      } else if (Number.isInteger(result)) {
        display = String(result);
      } else {
        display = result
          .toFixed(6)
          .replace(/0+$/, '')
          .replace(/\.$/, '');
      }
    } catch {
      display = 'Error';
    }
    justEvaluated = true;
  };

  const onKey = (label: string): void => {
    if (label === 'AC') {
      expression = '';
      display = '0';
      justEvaluated = false;
      syncDisplay();
      return;
    }

    if (label === '⌫') {
      if (justEvaluated) {
        expression = '';
        display = '0';
        justEvaluated = false;
      } else if (expression.length > 0) {
        expression = expression.slice(0, -1);
        display = expression || '0';
      }
      syncDisplay();
      return;
    }

    if (label === '=') {
      evaluate();
      syncDisplay();
      return;
    }

    if (label === '%') {
      if (expression) {
        expression = `(${expression})/100`;
        evaluate();
        syncDisplay();
      }
      return;
    }

    if (justEvaluated) {
      if (OPERATORS.has(label) && label !== '=') {
        expression = display === 'Error' ? '' : display;
      } else {
        expression = '';
      }
      justEvaluated = false;
    }

    expression += label;
    display = expression;
    syncDisplay();
  };

  body.addEventListener('click', (e) => {
    const btn = (e.target as HTMLElement).closest<HTMLElement>('[data-key]');
    if (btn?.dataset.key) {
      onKey(btn.dataset.key);
    }
  });

  const onKeyDown = (e: KeyboardEvent): void => {
    if (e.key >= '0' && e.key <= '9') onKey(e.key);
    else if (e.key === '.') onKey('.');
    else if (e.key === '+') onKey('+');
    else if (e.key === '-') onKey('−');
    else if (e.key === '*') onKey('×');
    else if (e.key === '/') {
      e.preventDefault();
      onKey('÷');
    } else if (e.key === 'Enter' || e.key === '=') onKey('=');
    else if (e.key === 'Backspace') onKey('⌫');
    else if (e.key === '%') onKey('%');
  };
  window.addEventListener('keydown', onKeyDown);

  wrap.append(body);
  root.append(wrap);
  return () => window.removeEventListener('keydown', onKeyDown);
}
