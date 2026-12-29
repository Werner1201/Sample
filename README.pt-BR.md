<p align="center">
  <img src="assets/sample.svg" width="148" height="148" alt="Amostra circular de sangue em uma lâmina de microscópio com formato de celular">
</p>
<h1 align="center">Sample</h1>

<p align="center"><strong>A Blood Android Native UI Framework</strong></p>

[English](README.md) · **Português do Brasil** · [API](API.pt-BR.md) · [Roadmap](#roadmap) · [Status do build](https://github.com/Werner1201/Sample/actions/workflows/android.yml)

Crie apps Android em [Blood](https://github.com/anomalyco/blood) que funcionem mesmo em modo avião. O Sample foi pensado para quem quer manter os dados no aparelho, seja numa caderneta de campo ou em um controle financeiro pessoal. O exemplo abre sem conta, servidor ou permissão de internet.

Quando alguém toca na tela, a `NativeActivity` do Android envia um evento que vira uma mensagem em Blood. Sua função de atualização devolve o próximo estado e o [ui.android](https://github.com/anomalyco/blood/tree/v0.0.26/pkg/ui/android) desenha a interface com Vulkan. O APK executa código ARM64 nativo e dispensa WebView, HTML, JavaScript e DEX.

> **Experimental · v0.3.0** — O contador demonstra uma tela funcional. Seu estado cabe em um único `u64`. O Android pode restaurar esse valor ao recriar a atividade. A persistência dos dados do usuário ainda está no roadmap.

## Uma tela em Blood

O [contador](example/counter.blood) começa em zero. Cada toque envia uma mensagem para `update`, função que você pode testar no computador sem iniciar um emulador.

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
  <img src="assets/counter.svg" width="220" alt="Contador Android marcando 2 após dois toques em Somar 1, com o botão Zerar abaixo">
</td>
</tr>
</table>

Toque duas vezes em **Somar 1** para chegar ao valor da prévia e depois em **Zerar** para voltar a zero. A prévia reproduz em vetor a captura do emulador.

## Criar, compilar e executar pelo terminal

A CLI é escrita em Blood. A instalação usa um arquivo-fonte da versão, sem clonar o repositório nem executar scripts PowerShell.

| Pacote | Responsabilidade |
| --- | --- |
| `sample` | Estado, escalas e geometria de gráficos |
| `sample.android` | Validação do projeto e geração do manifesto |
| `sample.cli` | Criação de projeto, compilação, assinatura e execução via ADB |

**Pré-requisitos** — Windows x64 com [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26), biblioteca padrão, Clang, lld-link, MSVC e Windows SDK para [compilar programas Blood no Windows](https://github.com/anomalyco/blood/blob/v0.0.26/docs/windows-bootstrap.md). Use JDK 21 no PATH, Android SDK Platform 35, Build Tools 35.0.0, platform-tools e NDK r28c. Defina `ANDROID_HOME` e `ANDROID_NDK_HOME` se estiverem fora do padrão.

No Prompt de Comando do Windows (cmd.exe), execute em uma pasta nova. Para a última linha, conecte um aparelho ARM64 com Vulkan 1.1 e Android 9+ ou um emulador compatível.

```bat
curl.exe -fL https://github.com/Werner1201/Sample/archive/refs/tags/v0.3.0.tar.gz -o sample-src.tar.gz
mkdir sample-sdk
tar.exe -xf sample-src.tar.gz -C sample-sdk --strip-components 1
cd sample-sdk
blood test --engine vm
blood build sample.cli.main -o sample.exe
set "PATH=%CD%;%PATH%"
sample setup
cd ..
sample new counter
cd counter
sample build
sample run
```

O comando `set` vale nesta janela. Para uso permanente, adicione a pasta sample-sdk ao PATH e mantenha sample.exe junto dos fontes. O setup baixa os pacotes oficiais do Blood uma vez. Se já tiver a versão 0.0.26 local, aponte `BLOOD_SOURCE` para ela e pule o setup.

Edite `main.blood` e as duas linhas de `sample.txt` (identificador e nome do aplicativo). O build gera `build/app.apk` e uma chave de teste local. O run recompila, instala e abre o app. Para escolher entre vários aparelhos, defina `ANDROID_SERIAL`. Veja a [API](API.pt-BR.md).

## Usar o núcleo em um projeto Blood

Execute o comando dentro de um projeto Blood existente. [O Blood resolve pacotes de terceiros por tags Git](https://github.com/anomalyco/blood/blob/v0.0.26/docs/guide/packages.md). Versione o arquivo `package.lock` gerado junto com seu projeto.

```sh
blood pkg add github:Werner1201/Sample@v0.3.0 --name sample
blood pkg add github:Werner1201/Sample@v0.3.0 --path android --name sample.android
```

```blood
test "converter um valor em pixels" {
    assert sample.position(25, 0, 100, 200) == 50
}
```

O comando importa o pacote puro `sample` para salvar e restaurar estado, calcular escalas e posicionar elementos de gráficos. Para criar telas e gerar APKs, instale a CLI conforme as instruções acima. O repositório e as [versões no GitHub](https://github.com/Werner1201/Sample/releases) distribuem apenas código-fonte. A [integração contínua](CI.pt-BR.md) compila e verifica o APK em uma máquina temporária.

## Roadmap

| Prioridade | O que falta | Como vamos avaliar |
| --- | --- | --- |
| 1 · Dados locais | Comparar a implementação de SQLite em Blood com o SQLite do Android pela camada nativa. Adicionar migrações, exportação e recuperação. | Salvar offline, encerrar o processo, atualizar o esquema e restaurar uma exportação sem perder registros. |
| 2 · Telas do dia a dia | Aceitar estado tipado, navegação, listas, campos editáveis e teclado. | Completar uma edição em várias telas usando Voltar, rotação e recriação do processo. |
| 3 · Acessibilidade | Avaliar a ponte de acessibilidade do Blood e alternativas da plataforma Android. | Verificar leitor de tela, ordem de foco, fontes ampliadas e movimento reduzido em aparelho físico. |
| 4 · Desempenho | Buscar a agilidade de um programa nativo em Blood. Comparar tarefas equivalentes no mesmo aparelho. | Publicar tempo de abertura a frio, tempo por quadro, pico de memória e tamanho do APK com testes reproduzíveis. Ainda não medimos equivalência de desempenho. |
| 5 · Portabilidade | Investigar renderização sem Vulkan, builds em Linux e outras arquiteturas Android. | Documentar quais combinações de aparelho e ferramentas passam nos testes de tela e toque. |

Sample é um projeto independente da Anomaly. [Licença MIT](LICENSE) · [Licença do Blood](https://github.com/anomalyco/blood/blob/v0.0.26/LICENSE)
