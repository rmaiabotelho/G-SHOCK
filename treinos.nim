import nigui
import std/os
import strutils

let nomeArquivo = "/home/rodrigo/Gdrive/DADOS/historico_treinos.csv"

# Procedimento para salvar os dados no formato CSV
proc salvarTreino(data, dist, tempo, passo, cal, cad: string) =
  if not fileExists(nomeArquivo):
    let cabecalho = "Data;Distancia (km);Tempo;Passo (/km);Calorias (kcal);Cadencia (spm)\n"
    let f = open(nomeArquivo, fmWrite)
    f.write(cabecalho)
    f.close()

  let linha = "$1;$2;$3;$4;$5;$6\n" % [data, dist, tempo, passo, cal, cad]
  
  let f = open(nomeArquivo, fmAppend)
  f.write(linha)
  f.close()
  echo "Treino salvo em CSV com sucesso!"

# Inicializa o ambiente gráfico da NiGui
app.init()

# Cria a janela principal
let janela = newWindow("Registro e Histórico de Treinos - G-Shock GBD-200")
janela.width = 750
janela.height = 480

# Container Horizontal Principal
let layoutPrincipal = newLayoutContainer(Layout_Horizontal)
layoutPrincipal.padding = 15
janela.add(layoutPrincipal)

# --- COLUNA DA ESQUERDA: FORMULÁRIO DE CADASTRO ---
let colEsquerda = newLayoutContainer(Layout_Vertical)
colEsquerda.width = 320
layoutPrincipal.add(colEsquerda)

proc adicionarCampo(parent: LayoutContainer, legenda: string): TextBox =
  let label = newLabel(legenda)
  let campo = newTextBox()
  parent.add(label)
  parent.add(campo)
  return campo

let txtData      = colEsquerda.adicionarCampo("Data (Ex: 31/05/2026):")
let txtDistancia = colEsquerda.adicionarCampo("Distância em km (Ex: 5.20):")
let txtTempo     = colEsquerda.adicionarCampo("Tempo (Ex: 00:26:15):")
let txtPasso     = colEsquerda.adicionarCampo("Passo Médio (Ex: 05:03):")
let txtCaloria   = colEsquerda.adicionarCampo("Calorias (Ex: 420):")
let txtCadencia  = colEsquerda.adicionarCampo("Cadência em spm (Ex: 172):")

let espaco = newLayoutContainer(Layout_Vertical)
espaco.height = 15
colEsquerda.add(espaco)

let btnSalvar = newButton("Salvar Treino")
colEsquerda.add(btnSalvar)

# --- COLUNA DA DIREITA: VISUALIZAÇÃO DOS TREINOS ---
let colDireita = newLayoutContainer(Layout_Vertical)
layoutPrincipal.add(colDireita)

let lblHistorico = newLabel("Histórico de Treinos Salvos:")
colDireita.add(lblHistorico)

let txtAreaHistorico = newTextArea()
txtAreaHistorico.editable = false
colDireita.add(txtAreaHistorico)

# Procedimento para formatar os treinos de forma vertical
proc atualizarLista() =
  if fileExists(nomeArquivo):
    try:
      let conteudo = readFile(nomeArquivo)
      # Removemos o .strip() daqui para manter as quebras de linha estruturais do CSV
      let linhas = conteudo.splitLines()
      
      if linhas.len > 1:
        var textoFinal = ""
        
        for i in countdown(linhas.len - 1, 1):
          # Ignora linhas completamente vazias no final do arquivo
          if linhas[i].strip() == "": continue
          
          let colunas = linhas[i].split(";")
          
          if colunas.len == 6:
            textoFinal.add("🏃‍♂️ --- TREINO REGISTRADO ---\n")
            textoFinal.add("📅 Data: " & colunas[0] & "\n")
            textoFinal.add("📏 Distância: " & colunas[1] & " km\n")
            textoFinal.add("⏱️ Tempo: " & colunas[2] & "\n")
            textoFinal.add("⚡ Passo Médio: " & colunas[3] & " /km\n")
            textoFinal.add("🔥 Calorias: " & colunas[4] & " kcal\n")
            textoFinal.add("👟 Cadência: " & colunas[5] & " spm\n")
            textoFinal.add("------------------------------------------\n\n")
        
        if textoFinal != "":
          txtAreaHistorico.text = textoFinal
        else:
          txtAreaHistorico.text = "Nenhum treino válido registrado ainda."
      else:
        txtAreaHistorico.text = "Nenhum treino registrado ainda."
    except:
      txtAreaHistorico.text = "Erro ao carregar o histórico."
  else:
    txtAreaHistorico.text = "Nenhum treino registrado ainda."

# Carrega os dados existentes logo ao abrir o programa
atualizarLista()

# Ação do botão ao ser clicado
btnSalvar.onClick = proc(event: ClickEvent) =
  salvarTreino(
    txtData.text,
    txtDistancia.text,
    txtTempo.text,
    txtPasso.text,
    txtCaloria.text,
    txtCadencia.text
  )
  
  txtDistancia.text = ""
  txtTempo.text = ""
  txtPasso.text = ""
  txtCaloria.text = ""
  txtCadencia.text = ""
  
  atualizarLista()

# Exibe a janela e roda o programa
janela.show()

app.run()