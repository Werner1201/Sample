<p align="center">
  <img src="assets/sample.svg" width="88" height="88" alt="Amostra de sangue em uma lâmina de microscópio com formato de celular">
</p>
<h1 align="center">Sample</h1>

<p align="center"><strong>A Blood Android Native UI Framework</strong></p>

[English](README.md) · **Português do Brasil** · [API](API.pt-BR.md) · [Roadmap](#roadmap) · [Build](https://github.com/Werner1201/Sample/actions/workflows/android.yml)

Crie apps Android em [Blood](https://github.com/anomalyco/blood) que funcionam em modo avião. O Sample usa `NativeActivity` e Vulkan para desenhar a interface em ARM64, sem WebView, HTML, JavaScript ou DEX.

<p align="center">
  <img src="assets/showcase.svg" width="100%" alt="Três telas do mesmo app. Focus em lilás, Today em laranja e Wallet em verde-água.">
</p>

**Experimental · v0.6.0** · [Instalação](#crie-compile-e-execute-no-windows) · [Exemplo completo](example/showcase/main.blood) · [Roadmap](#roadmap)

## Explore a galeria

As abas inferiores trocam a tela e a [paleta de cores](example/showcase/main.blood#L19). Os SVGs reproduzem estados testados no emulador. Abaixo, cada trecho em Blood mostra como a interação muda a interface.

<table>
<tr>
<td width="67%" valign="middle">

**Focus · Explore a semana**

Arraste a linha de domingo para quinta. O valor muda de 128 para 118 minutos e o marcador acompanha o dedo.

```blood
let minutes: [i64; 7] = [
    35, 87, 62, 118, 80, 96, 128
]
line_chart(
    mut v, "focus", width, minutes, day,
    t.accent, t.muted, |i| Msg.Day(i)
)
```

[Ver função completa](example/showcase/main.blood#L58)

</td>
<td width="33%" align="center" valign="middle">
  <img src="assets/focus.svg" width="214" alt="Gráfico lilás com quinta-feira selecionada e 118 minutos de foco">
</td>
</tr>
<tr>
<td width="67%" valign="middle">

**Today · Marque uma tarefa**

Toque na terceira tarefa. A rosca laranja passa de metade para três quartos, e o contador mostra 3 de 4.

```blood
let done = completed(mask)
donut_chart(
    mut v, "tasks", 108.0,
    [done, 4u64 - done],
    [t.accent, rgb(238, 224, 202)]
)
```

[Ver função completa](example/showcase/main.blood#L92)

</td>
<td width="33%" align="center" valign="middle">
  <img src="assets/today.svg" width="214" alt="Três tarefas concluídas em uma lista clara com rosca laranja">
</td>
</tr>
<tr>
<td width="67%" valign="middle">

**Wallet · Compare os gastos**

Toque em junho para voltar a maio. As barras usam o mesmo limite e o valor disponível sobe de R$ 580,00 para R$ 910,00.

```blood
let colors: [ui.Color; 3] = [
    t.accent,
    rgb(255, 192, 113),
    rgb(147, 178, 255)
]
for i in 0u64..3u64 {
    bar_chart(mut v, "spend-$i", width,
        values[i], 120000, colors[i])
}
```

[Ver função completa](example/showcase/main.blood#L127)

</td>
<td width="33%" align="center" valign="middle">
  <img src="assets/wallet.svg" width="214" alt="Orçamento de maio com barras de moradia, alimentação e viagens sobre fundo verde-escuro">
</td>
</tr>
</table>

### Rode a demonstração

A [galeria](example/showcase/main.blood) está na `main` e funciona com a CLI v0.6.0. Depois de [instalar a CLI](#crie-compile-e-execute-no-windows), execute em uma pasta nova no Prompt de Comando do Windows. O download substitui o contador inicial do projeto `studio`.

```bat
sample new studio && cd studio && ^
  curl.exe -fL https://raw.githubusercontent.com/Werner1201/Sample/main/example/showcase/main.blood ^
  -o main.blood && sample run
```

## Uma tela em Blood

O [contador](example/counter.blood) mostra o fluxo mínimo. Cada toque envia uma mensagem e a função `update` devolve o novo estado. Os testes rodam no computador, sem iniciar o emulador.

<table>
<tr>
<td valign="middle" width="70%">

```blood
namespace sample_app

@derive(Copy, Eq)
enum Msg { Add, Reset }

fn draw(count: u64, mut v: ui.View<Msg>) {
    page(mut v) { mut v =>
        heading(mut v, "title", "Sample")
        metric(mut v, "count", "$count")
        primary(mut v, "add", "Somar 1", .Add)
        secondary(mut v, "reset", "Zerar", .Reset)
    }
}

fn update(count: u64, msg: Msg) -> u64 {
    match msg {
        .Add => if count == std.u64.MAX { count } else { count + 1u64 }
        .Reset => 0u64
    }
}
```

</td>
<td align="center" valign="middle" width="30%">
  <img src="assets/counter.svg" width="220" alt="Contador Android marcando 2 depois de dois toques em Somar 1, com o botão Zerar abaixo">
</td>
</tr>
</table>

Toque duas vezes em **Somar 1** para ver 2. Toque em **Zerar** para voltar a zero. A imagem é uma reprodução vetorial da captura do emulador.

## Crie, compile e execute no Windows

A CLI é escrita em Blood. Instale os fontes de uma release e compile o executável localmente. Não é necessário clonar o repositório nem executar PowerShell para criar e compilar o app.

Instale [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26), sua biblioteca padrão, Clang, lld-link, MSVC e Windows SDK. Para o Android, use JDK 21, Android SDK Platform 35, Build Tools 35.0.0, platform-tools e NDK r28c. Defina `ANDROID_HOME` e `ANDROID_NDK_HOME` se estiverem fora dos caminhos padrão.

```bat
curl.exe -fL https://github.com/Werner1201/Sample/archive/refs/tags/v0.6.0.tar.gz -o sample-src.tar.gz
mkdir sample-sdk
tar.exe -xf sample-src.tar.gz -C sample-sdk --strip-components 1
cd sample-sdk
blood test --engine vm
blood build sample.cli.main -o sample.exe
set "PATH=%CD%;%PATH%"
sample setup
cd ..
sample new contador
cd contador
sample build
sample run
```

O `PATH` vale para esta janela. Para usar o comando em terminais novos, adicione a pasta `sample-sdk` ao PATH e mantenha `sample.exe` ao lado dos fontes.

O primeiro `sample setup` baixa uma cópia identificada dos fontes oficiais do Blood. Para usar fontes 0.0.26 que já estão no computador, defina `BLOOD_SOURCE` e pule esse passo.

`sample build` gera `build/app.apk` e uma chave local para desenvolvimento. `sample run` também instala e abre o app por ADB. O alvo atual é Android 9 ou superior, ARM64 e Vulkan 1.1. Para selecionar um dispositivo, defina `ANDROID_SERIAL`.

## Gráficos

```bat
sample new painel --charts
cd painel
sample run
```

Arraste o gráfico de linha para selecionar um ponto. O marcador acompanha a seleção. O pacote `sample.charts` calcula a escala, identifica o ponto tocado e determina a proporção de cada fatia da rosca. Consulte o [exemplo em Blood](example/charts/main.blood) e a [API](API.pt-BR.md#gráficos-e-navegação).

## Formulários e teclado

```bat
sample new contatos --forms
cd contatos
sample run
```

No [exemplo](example/forms/main.blood), toque em **Edit name**, selecione o campo, digite no teclado Android e confirme em **OK**. **Save** grava o estado. O botão Voltar fecha o formulário sem salvar. A interface principal é desenhada em Vulkan. A pequena ponte C/JNI abre o campo de texto do Android. O APK não contém classes Java ou Kotlin. O modo `--forms` ativa armazenamento local.

## Dados locais

```bat
sample new notas --storage
cd notas
sample run
```

O [exemplo persistente](example/persistent/main.blood) grava JSON versionado na pasta do app e preserva o estado entre execuções. Toque em **Save backup** e execute `sample export notas.backup.json` para copiar o último backup ao computador. Para enviar uma cópia de volta, use `sample import notas.backup.json --replace-backup`. Confirme **Restore** no app para substituir os dados ativos.

O formato JSON não tem criptografia própria. A cópia fica na pasta externa reservada ao aplicativo e é apagada na desinstalação. Guarde outra cópia em local seguro. Cada documento tem limite de 1 MiB e as gravações são síncronas. Veja o [contrato de persistência](API.pt-BR.md#persistência).

## Pacotes Blood

Os pacotes podem ser usados separadamente em um projeto Blood existente. O [gerenciador de pacotes do Blood](https://github.com/anomalyco/blood/blob/v0.0.26/docs/guide/packages.md) instala uma revisão por tag e grava a dependência em `package.lock`.

```sh
blood pkg add github:Werner1201/Sample@v0.6.0 --name sample
blood pkg add github:Werner1201/Sample@v0.6.0 --path charts --name sample.charts
blood pkg add github:Werner1201/Sample@v0.6.0 --path android --name sample.android
blood pkg add github:Werner1201/Sample@v0.6.0 --path storage --name sample.storage --caps Fs
```

`sample` oferece estado serializável, dinheiro, calendário e geometria. `sample.charts` fornece cálculos de gráficos. `sample.android` valida a configuração do app. `sample.storage` grava documentos JSON locais.

A CLI precisa ser compilada como programa principal porque o Blood 0.0.26 restringe o uso de capacidades na função `main` de uma dependência. Depois de compilar `sample.exe`, os projetos do app usam `sample new`, `sample build` e `sample run`.

## Roadmap

| Etapa | Objetivo | Como verificar |
| --- | --- | --- |
| Disponível · v0.6.0 | CLI, apps ARM64, armazenamento JSON, backups e formulários com teclado Android | Criar um app, salvar um registro e restaurá-lo após reiniciar |
| Disponível · v0.6.0 | Gráficos, histórico de navegação e listas virtualizadas de altura fixa | Selecionar pontos, abrir detalhes e voltar à posição anterior |
| A seguir | Temas reutilizáveis, edição embutida e preservação de rascunhos | Trocar a paleta e recriar a tela durante uma edição |
| A seguir | Armazenamento transacional e gravações fora da thread da interface | Medir a latência e testar a recuperação após interrupções |
| Depois | Linhas de altura variável, acessibilidade e desempenho em aparelhos físicos | Testar fontes ampliadas, leitor de tela e tempo por quadro em listas extensas |
| Em estudo | Alternativas ao Vulkan, builds em Linux e macOS e outras arquiteturas | Publicar uma matriz de dispositivos e ferramentas validados |

Os próximos itens são planos sem data definida. Ainda não há benchmarks comparativos publicados.

Sample é independente da Anomaly. [Licença MIT](LICENSE) · [Licença do Blood](https://github.com/anomalyco/blood/blob/v0.0.26/LICENSE)
