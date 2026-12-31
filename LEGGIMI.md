# Fantaneuro Europa: app installabile con archivio dati condiviso

Contenuto: `index.html` (l'app), `config.js` (collegamento all'archivio), `manifest.webmanifest` e `sw.js` (installazione sul telefono e uso veloce), `icons/`, `supabase/schema.sql` (database e regole di sicurezza).
Senza fare nulla l'app parte in modalità dimostrativa, come il prototipo: i dati restano sul dispositivo e non sono condivisi.

## 1. Archivio dati (Supabase, gratuito)
1. Crea un account su supabase.com e un nuovo progetto (regione UE, ad esempio Francoforte). Annota la password del database.
2. Menu SQL Editor, incolla tutto `supabase/schema.sql`, premi Run.
3. Menu Authentication, Providers, Email: lascia attivo l'accesso con email e password. Se vuoi evitare la conferma per email nei primi test, disattiva "Confirm email".
4. Menu Project Settings, API: copia "Project URL" e la chiave "anon public".
5. Apri `config.js` e incollali al posto delle virgolette vuote: `window.FANTA_CFG={url:"https://....supabase.co",key:"eyJ..."};`

## 2. Pubblicazione del sito (GitHub Pages, gratuito)
1. Crea un account su github.com e un repository pubblico, ad esempio `fantaneuro`.
2. Carica tutti i file di questa cartella (Add file, Upload files), mantenendo la cartella `icons`.
3. Settings, Pages, Source: "Deploy from a branch", branch `main`, cartella `/ (root)`. Dopo un minuto il sito è su `https://TUONOME.github.io/fantaneuro/`.
4. In Supabase, Authentication, URL Configuration, imposta quell'indirizzo come Site URL (serve ai link di conferma e di recupero password).
In alternativa va bene Netlify: trascini la cartella su app.netlify.com/drop.

## 3. Primo avvio
1. Apri il sito e premi "Registrati con l'invito": il PRIMO account creato diventa organizzatore (squadra 0). Usa la tua email.
2. Da "Giocatori" invita gli allenatori con email e squadra. L'app non spedisce email: avvisali tu, mandando il link del sito. Chi si registra con quell'indirizzo entra con la squadra assegnata; chi non è invitato viene rifiutato.
3. Ogni allenatore modifica solo la propria squadra (formazione, profilo, stemma). L'organizzatore modifica tutto (ruoli, opzioni, albo, calendario).

## 4. Installazione sul telefono
- iPhone: apri il sito in Safari, Condividi, "Aggiungi alla schermata Home".
- Android: in Chrome, menu a tre puntini, "Installa app".
Si apre a schermo intero con l'icona; le pagine già viste funzionano anche con poca rete.

## Cosa è condiviso e cosa no (versione 1)
Condiviso e aggiornato in tempo reale: profili e nomi squadra, formazioni inviate, registro invii, ruoli modificati, opzioni di calcolo, albo d'oro, inviti e account.
Ancora locale (ripartono dal prototipo a ogni apertura): risultati simulati e calendario, mercato e scambi, regolamento caricato, posta simulata. Vanno spostati nel database nel passo successivo, insieme ai voti reali.

## Sicurezza
- La chiave "anon" è pubblica per natura; i dati sono protetti dalle regole del database (solo utenti registrati leggono, ognuno scrive la propria squadra).
- Gli utenti registrati vedono nomi ed email degli altri membri della lega.
- Non inserire la chiave Highlightly nei file e non usare la chiave "service_role" nell'app.
- Le notifiche push e la pubblicazione negli store (App Store, Google Play) non sono incluse.
