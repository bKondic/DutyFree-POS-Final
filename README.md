# DutyFree POS

**Verzija 2.0 – integrirana testna verzija | 14. 12. 2026.**

DutyFree POS je studentska desktop aplikacija za simulaciju samoposlužne duty-free trgovine u zračnoj luci. Sustav omogućuje upravljanje trgovinom, izdavanje avionskih karata i DFC bonova te kupnju artikala virtualnim DFC kreditima.

Aplikacija radi lokalno (offline), bez internetske veze i vanjskog poslužitelja. Projekt je namijenjen učenju i demonstraciji, a ne stvarnoj naplati, fiskalizaciji ili poreznom obračunu.

## Arhitektura sustava

Projekt se sastoji od dvaju zasebnih Lazarus programa koji koriste jednu zajedničku SQLite bazu na istom računalu:

| Modul | Izvršna datoteka | Broj formi |
| --- | --- | ---: |
| Administrator | `admin/DutyFreePOS.exe` | 7 |
| Kupac | `kupac/DutyFreePOS.exe` | 5 |

Oba programa automatski pronalaze bazu `data/dutyfree.db` prema lokaciji svoje izvršne datoteke. Ručno postavljanje putanje više nije potrebno.

## Funkcionalnosti

### Administratorski dio

| Jedinica | Funkcionalnost |
| --- | --- |
| `uprijava` | Prijava administratora i provjera baze |
| `uadmin` | Nadzorna ploča, statistika i navigacija |
| `uartikli` | Dodavanje, uređivanje i deaktiviranje artikala, odabir kategorije |
| `uzalihe` | Pregled zaliha, naručivanje i zaprimanje robe |
| `uletoviiputnici` | Upravljanje letovima i putnicima, izdavanje avionskih karata |
| `udfc` | Pregled novčanika i transakcija te izdavanje DFC bonova |
| `uracuni` | Pregled računa, stavki računa i poreznih iznosa |

### Kupčev dio

| Jedinica | Funkcionalnost |
| --- | --- |
| `umain` | Prijava 14-znamenkastim barkodom avionske karte |
| `ukupac` | Pregled proizvoda, kategorije i košarica |
| `unadoplata` | Nadoplata DFC novčanika jednokratnim bonom |
| `upotvrdakupnje` | Pregled košarice, brisanje stavki i potvrda kupnje |
| `uracun` | Prikaz izdanog računa i preostalog salda |

## Tehnologije

- Object Pascal, Free Pascal 3.2.2 i Lazarus IDE 4.8
- Lazarus LCL i SQLdb
- SQLite 3 i 64-bitna biblioteka `sqlite3.dll`
- Windows 11 x64 (razvojno i testno okruženje)
- DB Browser for SQLite (opcionalno, za pregled baze)
- Git i GitHub za praćenje verzija projekta

## Preuzimanje i pokretanje

1. Preuzmite arhivu `DutyFree_POS_v2.0.zip` iz repozitorija i raspakirajte je.
2. Zadržite izvornu strukturu mapa `admin`, `kupac` i `data`.
3. Pokrenite `admin/DutyFreePOS.exe` za administratorski dio ili `kupac/DutyFreePOS.exe` za kupčev dio.
4. Provjerite nalazi li se `sqlite3.dll` uz svaki EXE te postoji li `data/dutyfree.db`.

Za pokretanje priloženih EXE datoteka nije potrebna instalacija Lazarusa. Za uređivanje izvornog koda otvorite odgovarajući `DutyFreePOS.lpi` u Lazarusu i pokrenite projekt tipkom F9. Izvršne datoteke moraju ostati u pripadajućim mapama.

### Demonstracijska prijava

Administratorski demo račun: `admin` / `admin123` (isključivo za demonstracijsku bazu). Kupac se prijavljuje barkodom aktivne avionske karte. Administrator može kreirati testnog putnika, let i kartu te izdati DFC bon za nadoplatu.

## Struktura projekta

```text
DutyFree_POS_v2.0/
├── admin/
│   ├── DutyFreePOS.lpi
│   ├── DutyFreePOS.lpr
│   ├── DutyFreePOS.exe
│   ├── sqlite3.dll
│   └── 7 parova .pas / .lfm datoteka
├── kupac/
│   ├── DutyFreePOS.lpi
│   ├── DutyFreePOS.lpr
│   ├── DutyFreePOS.exe
│   ├── sqlite3.dll
│   └── 5 parova .pas / .lfm datoteka
└── data/
    └── dutyfree.db
```

## Poslovna logika i baza podataka

DFC je virtualni kredit koji nema funkciju stvarnog novca. Izdavanje bona ne povećava saldo; saldo se povećava tek iskorištavanjem bona. Kupnja provjerava saldo i zalihe, evidentira račun i transakciju te ažurira stanje zaliha i novčanika u jednoj SQL transakciji.

U pojednostavljenom poreznom modelu projekta za EU letove obračunava se PDV prema stopi artikla, dok se za letove izvan EU primjenjuje 0 % PDV-a. Novčani iznosi u bazi pohranjuju se u cijelim centima.

Zajednička baza lokalna je datoteka. GitHub ne sinkronizira promjene salda, zaliha ili računa između različitih računala.

## Novosti u verziji 2.0

- Integrirane su poboljšane verzije svih 12 formi.
- Uređeni su raspored sučelja, skaliranje prozora i prikaz tablica.
- Uveden je automatski pronalazak zajedničke baze u oba programa.
- Dodan je padajući izbornik kategorija pri dodavanju artikla.
- Poboljšan je prilagodljivi raspored kartica proizvoda.
- Dodano je brisanje odabrane stavke košarice u potvrdi kupnje.
- Uklonjena su utvrđena nekompatibilna svojstva Lazarus formi.

## Trenutačno stanje i plan razvoja

Osnovni poslovni postupci i povezivanje obaju programa s bazom testirani su u Windows okruženju. Verzija je i dalje testna.

- Poznato ograničenje: pri istodobnom radu administratora i kupca može se pojaviti SQLite pogreška `database is locked`. Dok se problem ne riješi, preporučuje se uzastopno izvršavanje operacija, uz zatvaranje drugih aktivnih pregleda baze. Prije ponavljanja neuspjele kupnje ili nadoplate provjerite je li već evidentirana.
- Planirano je preimenovanje administratorskih formi i klasa u opisne nazive.
- Planirano je dodatno ujednačavanje sučelja i prikaza neto iznosa i PDV-a na kupčevu računu.

## Napomena

Projekt je rezultat timskog studentskog rada. Koristite isključivo demonstracijske podatke i lozinke. Prije testiranja koje mijenja podatke napravite sigurnosnu kopiju baze pri zatvorenim aplikacijama. Sustav nije namijenjen produkcijskoj upotrebi.
