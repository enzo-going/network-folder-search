# Network Folder Search

[![ci](https://github.com/enzo-going/network-folder-search/actions/workflows/lint.yml/badge.svg)](https://github.com/enzo-going/network-folder-search/actions/workflows/lint.yml)

Ferramenta local em PowerShell para **buscar arquivos por nome** em uma ou mais
pastas (locais ou compartilhamentos de rede). Ela varre as pastas configuradas
**apenas para leitura**, gera um catálogo local (`indice.csv`) e permite buscas
instantâneas sem varrer a rede a cada consulta.

> A ferramenta **não abre, move, renomeia nem altera** nenhum arquivo das pastas
> catalogadas. O catálogo é somente um índice de nomes/caminhos.

## Requisitos

- Windows com PowerShell 5.1 ou superior
- Acesso de leitura às pastas que serão catalogadas

## Configuração

As pastas a catalogar são definidas em um arquivo `config.json` local, que
**não é versionado**. Copie o exemplo e ajuste os caminhos:

```powershell
Copy-Item config.example.json config.json
```

`config.example.json`:

```json
{
  "searchRoots": [
    "\\\\fileserver.example.local\\Shared",
    "C:\\Example\\Documents"
  ],
  "indexFile": "indice.csv"
}
```

- `searchRoots`: uma ou mais pastas (caminhos UNC `\\servidor\share` ou locais `C:\...`).
- `indexFile`: nome do arquivo CSV (padrão `indice.csv`), sem caminho ou pasta.

O catálogo, o backup e os arquivos parciais ficam em
`%LOCALAPPDATA%\NetworkFolderSearch`, com acesso restrito à conta atual e ao
sistema. Agende a atualização na mesma conta que usa a busca. Para migrar uma
instalação anterior, gere o índice novo e revise as cópias antigas junto ao
script, sobretudo se a pasta era compartilhada.

## Uso

### 1. Gerar/atualizar o catálogo

```powershell
.\Atualizar-Indice.ps1
```

Ou dê duplo-clique em `Atualizar-Indice.bat`. Na primeira execução pode levar
alguns minutos, dependendo do volume de arquivos.

### 2. Buscar

```powershell
.\Buscar.ps1
```

Ou duplo-clique em `Buscar.bat`. Digite parte do nome do arquivo:

- Várias palavras = todas precisam aparecer no nome. O texto é procurado como
  está: `[`, `*` e `?` não são curingas.
- Acentos e maiúsculas são ignorados.
- **Filtro por tipo antes do termo**: `excel`, `planilha`, `word`, `doc`, `pdf`,
  `imagem`, `foto`, `slide` ou `zip`. Exemplos: `excel fechamento`, `pdf contrato`.
  Sozinho (`pdf`) lista todos os arquivos daquele tipo.
- Comandos: `!p` passa a procurar também no caminho da pasta, `!r` atualiza o
  catálogo, `!s` sai.

Se `Out-GridView` estiver disponível, os resultados abrem em uma janela
selecionável; ao selecionar um item, a pasta correspondente é aberta no
Explorer.

## Limitações

- O catálogo é uma "foto" do momento da varredura; rode `Atualizar-Indice.ps1`
  para refletir mudanças. Se a varredura falhar em alguma pasta ou devolver menos
  da metade dos arquivos do catálogo atual, o catálogo antigo é **mantido** e o
  resultado incompleto vai para `indice.parcial.csv` — uma queda de rede no meio
  da varredura não derruba a busca. Nesse caso o script sai com código **2**
  (configuração ausente: **1**), então uma tarefa agendada aparece como falha no
  Agendador em vez de "sucesso". A próxima atualização completa apaga o parcial.
- A busca é por **nome de arquivo**, não pelo conteúdo.
- Pontos de junção/links são ignorados para evitar loops.

## Testes

```powershell
.\tests\Testar-Atualizacao.ps1
```

Roda o `Atualizar-Indice.ps1` de verdade numa árvore de pastas criada no TEMP
(nenhuma pasta real é tocada) e confere o que está descrito acima: quais
arquivos entram no catálogo, os códigos de saída 1 e 2, o catálogo antigo
mantido quando a varredura vem incompleta e o parcial apagado na atualização
seguinte. O CI roda o mesmo script a cada push.

## Segurança / o que NÃO versionar

Estes itens ficam de fora do repositório (via `.gitignore`) por conterem dados
reais do ambiente:

- `config.json` (caminhos reais das suas pastas)
- `indice.csv` e qualquer `.csv` gerado (nomes e caminhos reais de arquivos)
- logs e arquivos temporários

Somente o código (`.ps1`/`.bat`), o `config.example.json` e este README são
versionados.

## Licença

Distribuído sob a licença MIT. Veja [LICENSE](LICENSE).
