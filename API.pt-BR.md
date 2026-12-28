# Referência da API

O Sample é voltado a aplicativos Android cujas telas e estados são escritos em Blood. Ele integra os pacotes oficiais ui, ui.kit e ui.android e empacota uma NativeActivity ARM64 com Vulkan. Um aplicativo Sample não contém código Java nem Kotlin.

## Adicionar o pacote a um aplicativo Blood

Com Blood 0.0.26, adicione a versão marcada ao workspace consumidor:

~~~powershell
blood pkg add github:Werner1201/Sample@v0.2.0 --name sample
~~~

Isso instala o pacote Blood puro chamado sample, incluindo as funções geométricas descritas abaixo. O comando não instala o Android NDK, o código-fonte oficial do Blood nem o script que gera APKs. Para gerar um APK, use o arquivo completo do SDK Sample da mesma release e siga o README principal.

## Criar uma tela

O adaptador de NativeActivity espera um arquivo Blood no namespace sample_app. Defina uma enumeração copiável para as mensagens, uma função draw e uma função update. O [contador de exemplo](example/counter.blood) é a menor tela completa.

~~~blood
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
~~~

Cada controle envia um valor Msg. O host encaminha toques por ui.android.route_with e redesenha a cena após uma ação. Chaves estáveis dos componentes preservam a identidade entre frames. As funções page, heading, metric, primary e secondary são exemplos em platform/android/widgets.blood. Elas ficam no namespace do aplicativo e podem ser ampliadas com as APIs padrão de ui.View.

## Estado e ciclo de vida Android

A superfície é `ui.android.Surface<Msg>`. O Sample cria a sessão em blood_android_open, entrega os eventos Android por blood_android_event e fecha o identificador generacional em blood_android_close. O exemplo atual guarda um valor u64 em um snapshot little-endian de oito bytes. O Android pode fornecer esse snapshot ao recriar a Activity. Ele serve para restaurar o estado da Activity, não como armazenamento persistente.

Aplicativos com mais estado devem serializar os dados em um formato limitado e versionado e usar o mesmo contrato de snapshot. Dados duráveis de um app local first, como lançamentos financeiros ou preferências, ainda precisam de armazenamento no próprio aplicativo. Tratamento de voltar, eventos de toque, agendamento de frames, desenho do atlas de texto e superfícies Vulkan vêm do host oficial ui.android fixado pelo projeto.

## Funções do pacote Blood puro

A tag também fornece o pacote Blood puro chamado sample.

| Função | Resultado |
| --- | --- |
| <code>sample.position(value, low, high, extent)</code> | Limita um valor com sinal e o mapeia para uma extensão inteira. Intervalo constante ou extensão não positiva retorna zero. |
| <code>sample.selected_point(touch, width, count)</code> | Mapeia uma posição de toque para o ponto mais próximo. Um toque negativo seleciona o último ponto. |
| <code>sample.chart(values, width, trend, touch)</code> | Retorna operações numéricas para barras com uma base comum ou uma linha com valores positivos e negativos. Entrada vazia retorna <code>[-1]</code>. |
| <code>sample.save(value, out)</code> e <code>sample.restore(data)</code> | Gravam e restauram o estado u64 de demonstração em oito bytes little-endian. Snapshot inválido restaura zero. |

Valores de gráfico são números inteiros, como centavos. Formatação, banco de dados e regras financeiras pertencem ao aplicativo. A string retornada por chart é um protocolo simples de geometria para consumidores que precisam das operações numéricas de desenho. A demonstração oficial do Sample renderiza controles com ui.View e Vulkan.

## Compilação no Windows

~~~powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1 -App .\example\counter.blood -BloodSource C:\src\blood-v0.0.26 -Sdk C:\Android\Sdk -Ndk C:\Android\Sdk\ndk\28.2.13676358 -Compiler C:\tools\blood\bin\blood.exe
~~~

BloodSource precisa corresponder ao Blood 0.0.26. Por padrão, o aplicativo é example/counter.blood. A saída fica em build/android, incluindo libsample.so e sample.apk. O script roda os testes Blood na VM, verifica o símbolo ANativeActivity_onCreate, empacota o manifesto Android nativo, confere assinatura e alinhamento de 16 KB e verifica que não há DEX.

Atualmente, a geração do APK tem como alvo hosts Windows x64 e aparelhos Android ARM64 com Vulkan 1.1. O SDK do aplicativo não contém Java, mas o host C oficial usa interfaces JNI do Android. O JDK é necessário para as ferramentas de assinatura do APK.
