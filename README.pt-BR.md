# Sample

**A Blood Android Native UI Framework**

[English](README.md) · **Português do Brasil** · [API](API.pt-BR.md) · [Roadmap](#roadmap) · [Status do build](https://github.com/Werner1201/Sample/actions/workflows/android.yml)

Crie apps Android em [Blood](https://github.com/anomalyco/blood) que funcionem mesmo em modo avião. O Sample foi pensado para quem quer manter os dados no aparelho, seja numa caderneta de campo ou em um controle financeiro pessoal. O exemplo abre sem conta, servidor ou permissão de internet.

Quando alguém toca na tela, a `NativeActivity` do Android envia um evento que vira uma mensagem em Blood. Sua função de atualização devolve o próximo estado e o [ui.android](https://github.com/anomalyco/blood/tree/v0.0.26/pkg/ui/android) desenha a interface com Vulkan. O APK executa código ARM64 nativo e dispensa WebView, HTML, JavaScript e DEX.

> **Experimental · v0.2.0** — O contador demonstra uma tela funcional. Seu estado cabe em um único `u64`. O Android pode restaurar esse valor ao recriar a atividade. A persistência dos dados do usuário ainda está no roadmap.

## Uma tela em Blood

Este é o [contador](example/counter.blood) sem o teste. Você pode testar a mesma função `update` no computador sem iniciar um emulador.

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

Toque duas vezes em **Somar 1** para ver o número 2. Toque em **Zerar** para voltar a 0. Para experimentar, altere os rótulos ou adicione uma ação.

## Compilar o exemplo Android

| Componente | Configuração testada |
| --- | --- |
| Computador | Windows x64, PowerShell e Git |
| Compilador | [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26) com a biblioteca padrão e `blood.exe` no PATH |
| Ferramentas Android | SDK Platform 35, Build Tools 35.0.0, NDK r28c e JDK 21 no PATH para assinatura |
| Aparelho | Android 9+ com ARM64 e Vulkan 1.1. Testado em emulador Android 15 com tradução ARM64 |

Execute no PowerShell. O segundo repositório fornece os pacotes oficiais do Blood e o suporte em C. Ajuste o caminho do SDK se a instalação estiver em outra pasta.

```powershell
git clone --branch v0.2.0 --depth 1 https://github.com/Werner1201/Sample.git
git clone --branch v0.0.26 --depth 1 -c core.autocrlf=false https://github.com/anomalyco/blood.git blood-026
cd Sample
$env:BLOOD_SOURCE = (Resolve-Path ..\blood-026).Path
$env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"
$env:ANDROID_NDK_HOME = "$env:ANDROID_HOME\ndk\28.2.13676358"
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

O script testa o exemplo, compila `libsample.so`, assina e verifica `build/android/sample.apk`. Para instalar em um aparelho de teste, use `adb install -r build/android/sample.apk`. O exemplo usa o identificador `br.dev.bloodsample` e uma chave local de desenvolvimento. Antes de distribuir seu app, defina seu próprio identificador e processo de assinatura.

Use `-App .\minha-tela.blood` para compilar outra tela. Consulte a [API](API.pt-BR.md) para entender os componentes e o ciclo de vida. O suporte oficial acessa serviços Android via JNI. Você pode desenvolver sem escrever Java ou Kotlin e sem configurar um projeto Gradle.

## Usar o núcleo em um projeto Blood

Execute o comando dentro de um projeto Blood existente. [O Blood resolve pacotes de terceiros por tags Git](https://github.com/anomalyco/blood/blob/v0.0.26/docs/guide/packages.md). Versione o arquivo `package.lock` gerado junto com seu projeto.

```sh
blood pkg add github:Werner1201/Sample@v0.2.0 --name sample
```

```blood
test "converter um valor em pixels" {
    assert sample.position(25, 0, 100, 200) == 50
}
```

O comando importa o pacote puro `sample` para salvar e restaurar estado, calcular escalas e posicionar elementos de gráficos. Para criar telas e gerar APKs, use o repositório completo conforme as instruções acima. O repositório e as [versões no GitHub](https://github.com/Werner1201/Sample/releases) distribuem apenas código-fonte. A [integração contínua](CI.pt-BR.md) compila e verifica o APK em uma máquina temporária.

## Roadmap

| Prioridade | O que falta | Como vamos avaliar |
| --- | --- | --- |
| 1 · Dados locais | Comparar a implementação de SQLite em Blood com o SQLite do Android pela camada nativa. Adicionar migrações, exportação e recuperação. | Salvar offline, encerrar o processo, atualizar o esquema e restaurar uma exportação sem perder registros. |
| 2 · Telas do dia a dia | Aceitar estado tipado, navegação, listas, campos editáveis e teclado. | Completar uma edição em várias telas usando Voltar, rotação e recriação do processo. |
| 3 · Acessibilidade | Avaliar a ponte de acessibilidade do Blood e alternativas da plataforma Android. | Verificar leitor de tela, ordem de foco, fontes ampliadas e movimento reduzido em aparelho físico. |
| 4 · Desempenho | Buscar a agilidade de um programa nativo em Blood. Comparar tarefas equivalentes no mesmo aparelho. | Publicar tempo de abertura a frio, tempo por quadro, pico de memória e tamanho do APK com testes reproduzíveis. Ainda não medimos equivalência de desempenho. |
| 5 · Portabilidade | Investigar renderização sem Vulkan, builds em Linux e outras arquiteturas Android. | Documentar quais combinações de aparelho e ferramentas passam nos testes de tela e toque. |

Sample é um projeto independente da Anomaly. [Licença MIT](LICENSE) · [Licença do Blood](https://github.com/anomalyco/blood/blob/v0.0.26/LICENSE)
