unit uPrijava;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, SQLite3Conn, SQLDB, Forms,
  Controls, Graphics, Dialogs, StdCtrls;

type

  { TForm1 }

  TForm1 = class(TForm)
    btnPrijava: TButton;
    btnProvjeriBazu: TButton;
    edtLozinka: TEdit;
    edtKorisnik: TEdit;
    lblStatusBaze: TLabel;
    lblLozinka: TLabel;
    lblPrijava: TLabel;
    lblKorisnik: TLabel;
    lblNaslov: TLabel;
    SQLite3Connection1: TSQLite3Connection;
    SQLQuery1: TSQLQuery;
    SQLTransaction1: TSQLTransaction;
    procedure btnPrijavaClick(Sender: TObject);
    procedure btnProvjeriBazuClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure lblNaslovClick(Sender: TObject);
    procedure SQLite3Connection1AfterConnect(Sender: TObject);
  private
    procedure PostaviPutanjuBaze;
    procedure PrilagodiSucelje;
  public
  end;

var
  Form1: TForm1;

implementation

uses
  uAdmin;

{$R *.lfm}

procedure TForm1.PostaviPutanjuBaze;
var
  PutanjaBaze: String;
  Mapa: String;
  p: Integer;
begin
  Mapa := ExtractFilePath(ParamStr(0));

  {$IFDEF DARWIN}
  // na Macu je program unutar DutyFreePOS.app/Contents/MacOS/ - izadi iz paketa
  p := Pos('.app/Contents/MacOS', Mapa);
  if p > 0 then
    Mapa := ExtractFilePath(Copy(Mapa, 1, p - 1));
  {$ENDIF}

  PutanjaBaze := ExpandFileName(
    Mapa +
    '..' + PathDelim +
    'data' + PathDelim +
    'dutyfree.db'
  );

  if not FileExists(PutanjaBaze) then
    raise Exception.Create(
      'SQLite baza nije pronadjena!' +
      LineEnding + PutanjaBaze
    );

  if SQLite3Connection1.Connected then
    SQLite3Connection1.Close;

  SQLite3Connection1.DatabaseName := PutanjaBaze;
  SQLite3Connection1.LoginPrompt := False;

  SQLTransaction1.Database := SQLite3Connection1;
  SQLite3Connection1.Transaction := SQLTransaction1;

  SQLQuery1.Database := SQLite3Connection1;
  SQLQuery1.Transaction := SQLTransaction1;
end;

procedure TForm1.PrilagodiSucelje;
var
  SirinaPolja: Integer;
  Sredina: Integer;
  Pocetak: Integer;
  DonjiDio: Integer;
  SirinaStatusa: Integer;
begin
  if csLoading in ComponentState then
    Exit;

  if not Assigned(lblNaslov) or
     not Assigned(lblStatusBaze) or
     not Assigned(btnPrijava) then
    Exit;

  Sredina := ClientWidth div 2;

  { Prilagodba sirine polja }
  SirinaPolja := ClientWidth div 3;

  if SirinaPolja < 220 then
    SirinaPolja := 220;

  if SirinaPolja > 420 then
    SirinaPolja := 420;

  Pocetak := Sredina - SirinaPolja div 2;

  { Glavni naslov }
  lblNaslov.Left := 20;
  lblNaslov.Top := 15;

  { Naslov administratorske prijave }
  lblPrijava.Left :=
    Sredina - lblPrijava.Width div 2;

  lblPrijava.Top := ClientHeight div 10;

  { Korisnicko ime }
  lblKorisnik.Left := Pocetak;
  lblKorisnik.Top := ClientHeight div 4;

  edtKorisnik.Left := Pocetak;
  edtKorisnik.Top :=
    lblKorisnik.Top + lblKorisnik.Height + 8;

  edtKorisnik.Width := SirinaPolja;

  { Lozinka }
  lblLozinka.Left := Pocetak;
  lblLozinka.Top :=
    edtKorisnik.Top + edtKorisnik.Height + 25;

  edtLozinka.Left := Pocetak;
  edtLozinka.Top :=
    lblLozinka.Top + lblLozinka.Height + 8;

  edtLozinka.Width := SirinaPolja;

  { Gumb za prijavu }
  btnPrijava.Width := 150;
  btnPrijava.Height := 38;

  btnPrijava.Left :=
    Sredina - btnPrijava.Width div 2;

  btnPrijava.Top :=
    edtLozinka.Top + edtLozinka.Height + 30;

  { Donji desni dio - provjera baze }
  DonjiDio := ClientHeight - 80;

  SirinaStatusa := 300;

  btnProvjeriBazu.Width := 135;
  btnProvjeriBazu.Height := 35;

  { Status baze uz desni rub }
  lblStatusBaze.Width := SirinaStatusa;
  lblStatusBaze.Height := 60;

  lblStatusBaze.Left :=
    ClientWidth - SirinaStatusa - 20;

  lblStatusBaze.Top := DonjiDio + 5;

  { Gumb lijevo od statusa baze }
  btnProvjeriBazu.Left :=
    lblStatusBaze.Left -
    btnProvjeriBazu.Width - 20;

  btnProvjeriBazu.Top := DonjiDio;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  { Minimalna velicina prozora }
  Constraints.MinWidth := 700;
  Constraints.MinHeight := 550;

  BorderStyle := bsSizeable;

  { Velicine fontova }
  lblNaslov.Font.Size := 18;
  lblNaslov.Font.Style := [fsBold];

  lblPrijava.Font.Size := 16;
  lblPrijava.Font.Style := [fsBold];

  lblKorisnik.Font.Size := 12;
  lblLozinka.Font.Size := 12;

  edtKorisnik.Font.Size := 12;
  edtLozinka.Font.Size := 12;

  btnPrijava.Font.Size := 12;
  btnProvjeriBazu.Font.Size := 11;

  lblStatusBaze.Font.Size := 11;

  { Automatska velicina oznaka }
  lblNaslov.AutoSize := True;
  lblPrijava.AutoSize := True;
  lblKorisnik.AutoSize := True;
  lblLozinka.AutoSize := True;

  lblStatusBaze.AutoSize := False;
  lblStatusBaze.WordWrap := True;

  { Pozicije kontrolira FormResize }
  lblNaslov.Anchors := [akLeft, akTop];
  lblPrijava.Anchors := [akLeft, akTop];
  lblKorisnik.Anchors := [akLeft, akTop];
  lblLozinka.Anchors := [akLeft, akTop];

  edtKorisnik.Anchors := [akLeft, akTop];
  edtLozinka.Anchors := [akLeft, akTop];

  btnPrijava.Anchors := [akLeft, akTop];
  btnProvjeriBazu.Anchors := [akLeft, akTop];
  lblStatusBaze.Anchors := [akLeft, akTop];

  PrilagodiSucelje;
end;

procedure TForm1.FormResize(Sender: TObject);
begin
  PrilagodiSucelje;
end;

procedure TForm1.lblNaslovClick(Sender: TObject);
begin
end;

procedure TForm1.SQLite3Connection1AfterConnect(
  Sender: TObject);
begin
end;

procedure TForm1.btnProvjeriBazuClick(Sender: TObject);
var
  BrojTablica: Integer;
  NiskeZalihe: Integer;
begin
  lblStatusBaze.Caption := 'Provjeravam bazu...';

  try
    PostaviPutanjuBaze;

    if not SQLite3Connection1.Connected then
      SQLite3Connection1.Open;

    SQLQuery1.Close;

    SQLQuery1.SQL.Text :=
      'SELECT COUNT(*) AS broj ' +
      'FROM sqlite_master ' +
      'WHERE type = ''table'' ' +
      'AND name NOT LIKE ''sqlite_%''';

    SQLQuery1.Open;

    BrojTablica :=
      SQLQuery1.FieldByName('broj').AsInteger;

    SQLQuery1.Close;

    SQLQuery1.SQL.Text :=
      'SELECT COUNT(*) AS broj ' +
      'FROM v_niske_zalihe';

    SQLQuery1.Open;

    NiskeZalihe :=
      SQLQuery1.FieldByName('broj').AsInteger;

    lblStatusBaze.Caption :=
      Format('Baza povezana! Tablice: %d, ' +
      'Niske zalihe: %d',
      [BrojTablica, NiskeZalihe]);

  except
    on E: Exception do
      lblStatusBaze.Caption :=
        'GRESKA: ' + E.Message;
  end;

  if SQLQuery1.Active then
    SQLQuery1.Close;

  if SQLTransaction1.Active then
    SQLTransaction1.Rollback;

  if SQLite3Connection1.Connected then
    SQLite3Connection1.Close;
end;

procedure TForm1.btnPrijavaClick(Sender: TObject);
var
  UspjesnaPrijava: Boolean;
  AdminProzor: TForm2;
begin
  if (Trim(edtKorisnik.Text) = '') or
     (edtLozinka.Text = '') then
  begin
    ShowMessage(
      'Molimo unesite valjano korisnicko ime i lozinku'
    );
    Exit;
  end;

  try
    PostaviPutanjuBaze;

    if not SQLite3Connection1.Connected then
      SQLite3Connection1.Open;

    try
      SQLQuery1.Close;

      SQLQuery1.SQL.Text :=
        'SELECT admin_id FROM administratori ' +
        'WHERE korisnicko_ime = :korisnik ' +
        'AND lozinka = :lozinka ' +
        'AND aktivan = 1';

      SQLQuery1.ParamByName('korisnik').AsString :=
        Trim(edtKorisnik.Text);

      SQLQuery1.ParamByName('lozinka').AsString :=
        edtLozinka.Text;

      SQLQuery1.Open;

      UspjesnaPrijava := not SQLQuery1.IsEmpty;

    finally
      SQLQuery1.Close;

      if SQLTransaction1.Active then
        SQLTransaction1.Rollback;

      if SQLite3Connection1.Connected then
        SQLite3Connection1.Close;
    end;

    if UspjesnaPrijava then
    begin
      edtLozinka.Clear;

      AdminProzor := TForm2.Create(Self);

      try
        AdminProzor.UcitajPregled(
          SQLite3Connection1.DatabaseName
        );

        Hide;

        try
          AdminProzor.ShowModal;
        finally
          Show;
        end;

      finally
        AdminProzor.Free;
      end;
    end
    else
    begin
      ShowMessage('Pogresno korisnicko ime ili lozinka!');
      edtLozinka.Clear;
      edtLozinka.SetFocus;
    end;

  except
    on E: Exception do
      ShowMessage('Greska: ' + E.Message);
  end;
end;

end.
