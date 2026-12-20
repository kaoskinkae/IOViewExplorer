import Foundation
let languages = ["English","Español","Français","Italiano","Deutsch","Português"]
let labels = [
 ["Open","Language","Quit","Refresh","Reading…","Read error"],
 ["Abrir","Idioma","Salir","Actualizar","Leyendo…","Error de lectura"],
 ["Ouvrir","Langue","Quitter","Actualiser","Lecture…","Erreur de lecture"],
 ["Apri","Lingua","Esci","Aggiorna","Lettura…","Errore di lettura"],
 ["Öffnen","Sprache","Beenden","Aktualisieren","Laden…","Lesefehler"],
 ["Abrir","Idioma","Sair","Atualizar","A ler…","Erro de leitura"]
]
let words = [
["About","Search devices or classes","Property","Type","Value","Filter properties","Original reference","Independent development","Copy","No results"],
["Acerca de","Buscar dispositivos o clases","Propiedad","Tipo","Valor","Filtrar propiedades","Programa original de referencia","Desarrollo independiente","Copiar","Sin resultados"],
["À propos de","Rechercher un appareil ou une classe","Propriété","Type","Valeur","Filtrer les propriétés","Logiciel de référence","Développement indépendant","Copier","Aucun résultat"],
["Informazioni su","Cerca dispositivi o classi","Proprietà","Tipo","Valore","Filtra proprietà","Programma di riferimento","Sviluppo indipendente","Copia","Nessun risultato"],
["Über","Geräte oder Klassen suchen","Eigenschaft","Typ","Wert","Eigenschaften filtern","Originalprogramm","Unabhängige Entwicklung","Kopieren","Keine Ergebnisse"],
["Sobre","Pesquisar dispositivos ou classes","Propriedade","Tipo","Valor","Filtrar propriedades","Programa de referência","Desenvolvimento independente","Copiar","Sem resultados"]]
let expandTitles = ["Expand all branches on open","Desplegar todas las ramas al abrir","Tout développer à l’ouverture","Espandi tutto all’apertura","Beim Öffnen alles aufklappen","Expandir tudo ao abrir"]
let sidebarTitles = ["Show sidebar","Mostrar barra lateral","Afficher la barre latérale","Mostra barra laterale","Seitenleiste einblenden","Mostrar barra lateral"]
let preferenceText = [
"Settings|View|Search|Refresh|Properties|General|Startup plane|Startup bookmark|None|Show full path|Show child counts|Match case|Include classes|Include paths|Automatic refresh|Interval|Prefer hexadecimal|Alternate row colors|Dark mode|Return to live registry|Text size|Layout|Tree|Columns",
"Ajustes|Visualización|Buscar|Actualizar|Propiedades|General|Plano al iniciar|Marcador al iniciar|Ninguno|Mostrar ruta completa|Mostrar número de hijos|Distinguir mayúsculas|Incluir clases|Incluir rutas|Actualización automática|Intervalo|Preferir hexadecimal|Alternar colores de filas|Modo oscuro|Volver al registro en vivo|Tamaño del texto|Vista|Árbol|Columnas",
"Réglages|Affichage|Recherche|Actualiser|Propriétés|Général|Plan initial|Signet initial|Aucun|Afficher le chemin|Nombre d’enfants|Respecter la casse|Inclure les classes|Inclure les chemins|Actualisation automatique|Intervalle|Préférer hexadécimal|Alterner les lignes|Mode sombre|Registre en direct|Taille du texte|Vue|Arbre|Colonnes",
"Impostazioni|Vista|Cerca|Aggiorna|Proprietà|Generali|Piano iniziale|Preferito iniziale|Nessuno|Mostra percorso|Numero di figli|Maiuscole e minuscole|Includi classi|Includi percorsi|Aggiornamento automatico|Intervallo|Preferisci esadecimale|Alterna colori righe|Modalità scura|Registro in tempo reale|Dimensioni testo|Vista|Albero|Colonne",
"Einstellungen|Ansicht|Suche|Aktualisieren|Eigenschaften|Allgemein|Startebene|Startlesezeichen|Keines|Pfad anzeigen|Anzahl der Kinder|Groß-/Kleinschreibung|Klassen einbeziehen|Pfade einbeziehen|Automatisch aktualisieren|Intervall|Hexadezimal bevorzugen|Zeilenfarben wechseln|Dunkelmodus|Live-Registrierung|Textgröße|Ansicht|Baum|Spalten",
"Ajustes|Visualização|Buscar|Atualizar|Propriedades|Geral|Plano inicial|Marcador inicial|Nenhum|Mostrar caminho|Número de filhos|Diferenciar maiúsculas|Incluir classes|Incluir caminhos|Atualização automática|Intervalo|Preferir hexadecimal|Alternar cores das linhas|Modo escuro|Voltar ao registro ao vivo|Tamanho do texto|Vista|Árvore|Colunas"
].map { $0.components(separatedBy:"|") }

