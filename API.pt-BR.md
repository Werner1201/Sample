# Referência da API

O Sample é voltado a aplicativos Android cujas telas e estados são escritos em Blood. Ele integra os pacotes oficiais ui, ui.kit e ui.android e empacota uma NativeActivity ARM64 com Vulkan. Um aplicativo Sample não contém código Java nem Kotlin.

## Adicionar o pacote a um aplicativo Blood

Com Blood 0.0.26, adicione a versão marcada ao workspace consumidor:

~~~sh
blood pkg add github:Werner1201/Sample@v0.6.0 --name sample
~~~

O pacote puro é independente do Android. Para compilar um APK, instale a CLI conforme o [guia em português](README.pt-BR.md).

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

O modo persistente usa um modelo tipado e mantém os dados locais entre processos.

## Funções do pacote Blood puro

A tag também fornece o pacote Blood puro chamado sample.

| Função | Resultado |
| --- | --- |
| <code>sample.position(value, low, high, extent)</code> | Limita um valor com sinal e o mapeia para uma extensão inteira. Intervalo constante ou extensão não positiva retorna zero. |
| <code>sample.selected_point(touch, width, count)</code> | Mapeia uma posição de toque para o ponto mais próximo. Um toque negativo seleciona o último ponto. |
| <code>sample.chart(values, width, trend, touch)</code> | Retorna operações numéricas para barras com uma base comum ou uma linha com valores positivos e negativos. Entrada vazia retorna <code>[-1]</code>. |
| <code>sample.save(value, out)</code> e <code>sample.restore(data)</code> | Gravam e restauram o estado u64 de demonstração em oito bytes little-endian. Snapshot inválido restaura zero. |

Valores de gráfico são números inteiros, como centavos. Formatação, banco de dados e regras financeiras pertencem ao aplicativo. A string retornada por chart é um protocolo simples de geometria para consumidores que precisam das operações numéricas de desenho. A demonstração oficial do Sample renderiza controles com ui.View e Vulkan.

## Projeto da CLI

Use `sample new meuapp` em uma pasta gravável. O nome começa com uma letra minúscula e aceita letras ASCII minúsculas, números e sublinhados. A CLI recusa pastas existentes. No diretório criado, edite main.blood e sample.txt. A primeira linha do arquivo de configuração é um ID como dev.sample.meuapp. A segunda é o nome exibido.

`sample build` testa o aplicativo e cria build/app.apk. `sample run` também instala com adb install -r e inicia a NativeActivity. Mantenha build/debug.keystore para atualizar a mesma instalação de teste. Não distribua a chave. Uma assinatura de produção precisa de configuração própria.

## Persistência

O comando `sample new notas --storage` gera um [exemplo completo](example/persistent/main.blood). A terceira linha de sample.txt seleciona `storage=json`. O modo tradicional de duas linhas continua usando u64. Os projetos persistentes usam `Model` e um `Msg` copiável.

| Função | Responsabilidade |
| --- | --- |
| `initial() -> Model` | Iniciar um estado vazio. |
| `draw(state: Model, mut v: ui.View<Msg>)` | Desenhar o modelo atual. |
| `update(mut state: Model, msg: Msg)` | Aplicar uma ação normal. |
| `encode(state: Model) -> str` | Gerar JSON determinístico só com os campos duráveis. |
| `decode(payload: str) -> Option<Model>` | Validar tipos, versões e limites da aplicação. Retornar .None para dados inválidos. |
| `storage_action(msg: Msg) -> u8` | 0 atualiza o modelo, 1 grava um backup e 2 restaura. Solicite confirmação antes de enviar 2. |
| `storage_notice(mut state: Model, code: u8)` | 1 indica backup salvo, 2 restauração concluída, 3 erro de leitura ou gravação e 4 falha na restauração. |

O pacote `sample.storage` aceita um documento UTF-8 de até 1 MiB. O formato 2 contém version, app e data. No formato 1, payload continha JSON serializado como texto. O leitor migra o formato 1 após validar o identificador e o conteúdo. O formato interno dos dados é responsabilidade do aplicativo. Não existe migração automática de bancos SQLite ou de snapshots da versão 0.3.

A NativeActivity fornece os diretórios do Android. O arquivo privado sample.json só é substituído após uma alteração durável validada. Se a leitura inicial falhar, as gravações comuns ficam bloqueadas. Uma restauração confirmada pode recuperar o app. O backup manual sample-backup.json é separado. O comando export copia o último backup salvo, não uma leitura em tempo real. O comando import substitui apenas esse backup. Ambas as operações usam ADB e respeitam ANDROID_SERIAL.

As funções initial e decode podem solicitar `needs { std.sys.Clock }`. A CLI prepara o suporte para a NativeActivity do Blood 0.0.26 durante o build. O SDK não ativa o bsqlite. No teste isolado em Android ARM64 com tradução, a biblioteca compilou, mas a gravação não foi concluída. Ainda é necessário investigar em aparelhos físicos.

## Formulários

`sample new contatos --forms` gera o [exemplo de edição](example/forms/main.blood). Para adaptar um projeto persistente, mantenha a terceira linha `storage=json`, adicione `forms=native` na quarta linha de sample.txt e implemente estas funções no namespace sample_app.

| Função | Comportamento |
| --- | --- |
| `editor(state: Model, msg: Msg) -> Option<Editor>` | Retorne .None ou um Editor com id positivo, title, value, numeric e limit. O limite padrão é 80 unidades UTF-16 e o máximo é 512. |
| `edited(mut state: Model, field: u32, value: Option<str>)` | Recebe o rascunho UTF-8 quando a tela recupera o foco. .None indica falha ao abrir ou ler o editor. |
| `back(mut state: Model) -> bool` | Retorne true quando o app tratou Voltar. Na tela inicial, false devolve o evento ao Android. |

O diálogo só altera o rascunho. Fechar o teclado ou o diálogo não grava o formulário. Para mensagens transitórias, retorne 3 em storage_action para evitar serialização. Use 0 ao salvar, 1 para backup e 2 para restauração confirmada. Mantenha rascunhos separados dos campos que encode grava. O modo usa o evento clássico de Voltar, sem animações preditivas.

Os [componentes](platform/android/forms.blood) incluem form_field, choice, form_error, numeric_pad e month_grid. A grade recebe sete rótulos de domingo a sábado e devolve o dia selecionado. Use sample.month_days e sample.first_weekday para o calendário gregoriano.

`sample.money_cents("12,34", 9999)` retorna .Some(1234u64). Aceita ponto ou vírgula com até duas casas, sem agrupamento nem sinal. Informe o limite em centavos. Use sample.money_label para exibir reais e sample.append_cent_digit para o teclado de centavos.

## Gráficos e navegação

O pacote puro `sample.charts` calcula a escala vertical com zero, a posição do toque e os pesos da rosca. A CLI inclui os [componentes Android](platform/android/charts.blood) no namespace sample_app. Veja o [exemplo completo](example/charts/main.blood).

- `line_chart(mut v, key, width, data, selected, positive, negative, pick)` recebe até 24 valores i64, um índice válido e uma função de u64 para Msg. Deslizar sobre o gráfico seleciona valores e captura o gesto. Forneça também controles de seleção por texto.
- `bar_chart(mut v, key, width, value, largest, ink)` anima a proporção entre dois u64. Use o mesmo máximo nas barras comparáveis.
- `donut_chart(mut v, key, size, data, colors)` recebe até 32 pesos u64 com uma cor por peso. Inclua valores e nomes na legenda do app.
- `sample.RouteStack {}` guarda as últimas 16 páginas u8. Use push antes de avançar, pop ao voltar e clear para retornar à raiz. A pilha é transitória.
- Em projetos com forms=native, acrescente `lists=virtual` na quinta linha de sample.txt e implemente `sync_list(mut state: Model, scene: ui.Scene<Msg>) -> bool`. Consulte `scene.eph.scroll_at(id, scene.now_ns).x`, divida pela altura da linha e retorne true só quando o índice mudar. Use `virtual_rows(mut v, key, count, anchor, height, row)` dentro de um scroll. A função row recebe a view mutável e o índice u64. Linhas com alturas diferentes precisam de outro layout.
