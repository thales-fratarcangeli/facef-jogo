# FACEF

Jogo de tiro e terror em primeira pessoa, feito em **Godot 4.8**: seis amigos entram numa faculdade assombrada e soltam sem querer o Facef, um livro possuído movido a boletos.

- História completa: faculdade e laboratório, ônibus, motos, posto de gasolina e um final no espaço
- Sozinho ou pela internet, com controle ou teclado e mouse
- Tudo em português, com vozes geradas no próprio computador

## Rodar

1. Instale o Godot 4.8.
2. Copie `projeto/servidor.exemplo.json` para `projeto/servidor.json`. Só o jogo pela internet e a atualização automática usam os valores dele.
3. Crie `projeto/versao.json` com `{"v": "0-teste"}`.
4. Abra `projeto/project.godot` no Godot, espere importar e aperte F5.

## Pastas

| Pasta | O que tem |
|---|---|
| `projeto/` | O jogo: cenas, scripts, shaders, modelos, sons e vozes |
| `servidor/` | Servidor das partidas, das atualizações e do instalador do Windows |
| `lancador/` | O programa que atualiza e abre o jogo |
| `ferramentas/` | Geração de personagens, vozes e sons, e a bateria de testes |

Chaves, relatórios de erro e programas baixados (Godot, Blender, modelos de voz) ficam de fora do repositório.

## Créditos

Autores e licenças dos modelos, roupas, texturas e sons em [`projeto/assets/creditos.txt`](projeto/assets/creditos.txt).
