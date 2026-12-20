
unit uRacuni;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, SQLite3Conn, SQLDB, DB, Forms, Controls, Graphics, Dialogs,
  StdCtrls, DBGrids, ExtCtrls;

type

  { TfrmRacuni }

  TfrmRacuni = class(TForm)
    btnPrikaziStavke: TButton;
    btnOsvjeziRacune: TButton;
    btnZatvoriRacune: TButton;
    DataSourceRacuni: TDataSource;
    DataSourceStavke: TDataSource;
    DBGridRacuni: TDBGrid;
    DBGridStavke: TDBGrid;
    lblNaslovRacuni: TLabel;
    lblBrojRacuna: TLabel;
    lblUkupnaProdaja: TLabel;
    lblUkupnoPDV: TLabel;
    lblProdajaEU: TLabel;
    lblProdajaIzvanEU: TLabel;
    lblNaslovStavke: TLabel;
    pnlFooter: TPanel;
    pnlStavkeAkcije: TPanel;
    pnlStatistika: TPanel;
    SQLite3ConnectionRacuni: TSQLite3Connection;
    SQLQueryRacuni: TSQLQuery;
    SQLQueryStavke: TSQLQuery;
    SQLTransactionRacuni: TSQLTransaction;

    procedure btnOsvjeziRacuneClick(Sender: TObject);
    procedure btnPrikaziStavkeClick(Sender: TObject);
    procedure btnZatvoriRacuneClick(Sender: TObject);
    procedure FormResize(Sender: TObject);

  private

  public
    procedure UcitajRacune(const PutanjaBaze: string);
    procedure UcitajStavke;
  end;

var
  frmRacuni: TfrmRacuni;

implementation

{$R *.lfm}

function CentiUDFC(IznosCenti: Int64): string;
begin
  Result :=
    FormatFloat('0.00', IznosCenti / 100.0) +
    ' DFC';
end;


{ UCITAVANJE STAVKI RACUNA }

procedure TfrmRacuni.UcitajStavke;
var
  RacunID: Integer;
begin
  RacunID := 0;

  if SQLQueryRacuni.Active then
  begin
    if not SQLQueryRacuni.IsEmpty then
      RacunID :=
        SQLQueryRacuni.FieldByName('ID').AsInteger;
  end;

  SQLQueryStavke.Close;

  SQLQueryStavke.SQL.Text :=
    'SELECT ' +
    's.pozicija AS Pozicija, ' +
    's.sifra_artikla AS Sifra, ' +
    's.naziv_artikla AS Artikl, ' +
    's.kolicina AS Kolicina, ' +
    'printf(''%.2f'', ' +
    's.jedinicna_neto_centi / 100.0) ' +
    'AS Neto_po_komadu_DFC, ' +
    's.primijenjeni_pdv_postotak AS PDV_posto, ' +
    'printf(''%.2f'', ' +
    's.jedinicna_ukupno_centi / 100.0) ' +
    'AS Cijena_po_komadu_DFC, ' +
    'printf(''%.2f'', ' +
    's.ukupno_stavke_centi / 100.0) ' +
    'AS Ukupno_stavke_DFC ' +
    'FROM stavke_racuna s ' +
    'WHERE s.racun_id = :racun_id ' +
    'ORDER BY s.pozicija';

  SQLQueryStavke.ParamByName('racun_id').AsInteger :=
    RacunID;

  SQLQueryStavke.Open;
end;


{ GUMB OSVJEZI PODATKE }

procedure TfrmRacuni.btnOsvjeziRacuneClick(Sender: TObject);
begin
  try
    UcitajRacune(
      SQLite3ConnectionRacuni.DatabaseName
    );
  except
    on E: Exception do
      ShowMessage('Greška: ' + E.Message);
  end;
end;


{ GUMB PRIKAZI STAVKE }

procedure TfrmRacuni.btnPrikaziStavkeClick(Sender: TObject);
begin
  try
    UcitajStavke;
  except
    on E: Exception do
      ShowMessage(
        'Greška pri učitavanju stavki: ' + E.Message
      );
  end;
end;


{ GUMB ZATVORI }

procedure TfrmRacuni.btnZatvoriRacuneClick(Sender: TObject);
begin
  SQLQueryStavke.Close;
  SQLQueryRacuni.Close;

  if SQLTransactionRacuni.Active then
    SQLTransactionRacuni.Rollback;

  if SQLite3ConnectionRacuni.Connected then
    SQLite3ConnectionRacuni.Close;

  Close;
end;


{ AUTOMATSKO SKALIRANJE SUCELJA }

procedure TfrmRacuni.FormResize(Sender: TObject);
var
  Razmak: Integer;
  SirinaSadrzaja: Integer;
  LijeviRub: Integer;
  DonjiRub: Integer;
  GornjiRub: Integer;
  VisinaGumba: Integer;
  DostupnaVisina: Integer;
  VisinaPrveTablice: Integer;
begin
  if csLoading in ComponentState then
    Exit;

  if csDestroying in ComponentState then
    Exit;

  if not Assigned(DBGridRacuni) or
     not Assigned(DBGridStavke) or
     not Assigned(btnPrikaziStavke) or
     not Assigned(btnOsvjeziRacune) or
     not Assigned(btnZatvoriRacune) or
     not Assigned(lblNaslovRacuni) or
     not Assigned(lblNaslovStavke) or
     not Assigned(lblBrojRacuna) or
     not Assigned(lblProdajaEU) or
     not Assigned(lblProdajaIzvanEU) or
     not Assigned(lblUkupnaProdaja) or
     not Assigned(lblUkupnoPDV) then
    Exit;

  Razmak := 16;

  { SIRINA SADRZAJA }

  SirinaSadrzaja := ClientWidth - 2 * Razmak;

  if SirinaSadrzaja > 1280 then
    SirinaSadrzaja := 1280;

  if SirinaSadrzaja <= 0 then
    Exit;

  LijeviRub :=
    (ClientWidth - SirinaSadrzaja) div 2;

  { VISINA SADRZAJA }

  VisinaGumba := btnOsvjeziRacune.Height;

  if btnZatvoriRacune.Height > VisinaGumba then
    VisinaGumba := btnZatvoriRacune.Height;

  DonjiRub :=
    ClientHeight - Razmak - VisinaGumba;

  GornjiRub :=
    lblNaslovRacuni.Top +
    lblNaslovRacuni.Height + 8;

  DostupnaVisina :=
    DonjiRub -
    GornjiRub -
    btnPrikaziStavke.Height -
    lblNaslovStavke.Height -
    4 * Razmak;

  if DostupnaVisina < 120 then
    Exit;

  { 55 POSTO ZA RACUNE, 45 POSTO ZA STAVKE }

  VisinaPrveTablice :=
    (DostupnaVisina * 55) div 100;

  { GORNJA STATISTIKA }

  lblBrojRacuna.Left := LijeviRub;
  lblProdajaEU.Left := LijeviRub;
  lblProdajaIzvanEU.Left := LijeviRub;

  lblUkupnaProdaja.Left := LijeviRub + 384;
  lblUkupnoPDV.Left := LijeviRub + 384;

  { DONJI GUMBI }

  btnOsvjeziRacune.Left := LijeviRub;
  btnOsvjeziRacune.Top := DonjiRub;

  btnZatvoriRacune.Left :=
    LijeviRub + SirinaSadrzaja -
    btnZatvoriRacune.Width;

  btnZatvoriRacune.Top := DonjiRub;

  { GORNJA TABLICA }

  lblNaslovRacuni.Left := LijeviRub;

  DBGridRacuni.SetBounds(
    LijeviRub,
    GornjiRub,
    SirinaSadrzaja,
    VisinaPrveTablice
  );

  { GUMB PRIKAZI STAVKE }

  btnPrikaziStavke.Left := LijeviRub;

  btnPrikaziStavke.Top :=
    DBGridRacuni.Top +
    DBGridRacuni.Height + Razmak;

  { NASLOV DONJE TABLICE }

  lblNaslovStavke.Left := LijeviRub;

  lblNaslovStavke.Top :=
    btnPrikaziStavke.Top +
    btnPrikaziStavke.Height + Razmak;

  { DONJA TABLICA }

  DBGridStavke.SetBounds(
    LijeviRub,
    lblNaslovStavke.Top +
    lblNaslovStavke.Height + Razmak,
    SirinaSadrzaja,
    DostupnaVisina - VisinaPrveTablice
  );
end;


{ UCITAVANJE RACUNA I STATISTIKE }

procedure TfrmRacuni.UcitajRacune(
  const PutanjaBaze: string);
var
  Q: TSQLQuery;
begin
  if not FileExists(PutanjaBaze) then
    raise Exception.Create(
      'SQLite baza nije pronađena!'
    );

  SQLQueryStavke.Close;
  SQLQueryRacuni.Close;

  if SQLTransactionRacuni.Active then
    SQLTransactionRacuni.Rollback;

  SQLite3ConnectionRacuni.DatabaseName := PutanjaBaze;

  if not SQLite3ConnectionRacuni.Connected then
    SQLite3ConnectionRacuni.Open;

  { 1. POPIS RACUNA }

  SQLQueryRacuni.SQL.Text :=
    'SELECT ' +
    'r.racun_id AS ID, ' +
    'r.broj_racuna AS Broj_racuna, ' +
    'r.datum_izdavanja AS Datum, ' +
    'p.ime || '' '' || p.prezime AS Putnik, ' +
    'l.broj_leta AS Let, ' +
    'r.porezni_rezim AS Rezim, ' +
    'printf(''%.2f'', r.iznos_neto_centi / 100.0) ' +
    'AS Neto_DFC, ' +
    'printf(''%.2f'', r.iznos_pdv_centi / 100.0) ' +
    'AS PDV_DFC, ' +
    'printf(''%.2f'', r.ukupno_centi / 100.0) ' +
    'AS Ukupno_DFC ' +
    'FROM racuni r ' +
    'JOIN avionske_karte ak ON ak.karta_id = r.karta_id ' +
    'JOIN putnici p ON p.putnik_id = ak.putnik_id ' +
    'JOIN letovi l ON l.let_id = ak.let_id ' +
    'ORDER BY r.datum_izdavanja DESC, r.racun_id DESC';

  SQLQueryRacuni.Open;

  { 2. STAVKE PRVOG RACUNA }

  UcitajStavke;

  { 3. STATISTIKA PRODAJE }

  Q := TSQLQuery.Create(nil);
  try
    Q.Database := SQLite3ConnectionRacuni;
    Q.Transaction := SQLTransactionRacuni;

    Q.SQL.Text :=
      'SELECT ' +
      'COUNT(*) AS broj, ' +
      'COALESCE(SUM(ukupno_centi), 0) AS ukupno, ' +
      'COALESCE(SUM(iznos_pdv_centi), 0) AS pdv, ' +
      'COALESCE(SUM(CASE WHEN porezni_rezim = ''EU'' ' +
      'THEN ukupno_centi ELSE 0 END), 0) AS eu, ' +
      'COALESCE(SUM(CASE WHEN ' +
      'porezni_rezim = ''IZVAN_EU'' ' +
      'THEN ukupno_centi ELSE 0 END), 0) AS izvan_eu ' +
      'FROM racuni';

    Q.Open;

    lblBrojRacuna.Caption :=
      'Broj računa: ' +
      Q.FieldByName('broj').AsString;

    lblUkupnaProdaja.Caption :=
      'Ukupna prodaja: ' +
      CentiUDFC(Q.FieldByName('ukupno').AsLargeInt);

    lblUkupnoPDV.Caption :=
      'Ukupni PDV: ' +
      CentiUDFC(Q.FieldByName('pdv').AsLargeInt);

    lblProdajaEU.Caption :=
      'Prodaja EU: ' +
      CentiUDFC(Q.FieldByName('eu').AsLargeInt);

    lblProdajaIzvanEU.Caption :=
      'Prodaja izvan EU: ' +
      CentiUDFC(Q.FieldByName('izvan_eu').AsLargeInt);

    Q.Close;
  finally
    Q.Free;
  end;
end;

end.

