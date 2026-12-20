                                  unit uArtikli;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, SQLDB, DB, SQLite3Conn, Forms,
  Controls, Graphics, Dialogs, StdCtrls, DBGrids, ExtCtrls;

type

  { TfrmArtikli }

  TfrmArtikli = class(TForm)
    btnOsvjeziArtikle: TButton;
    btnZatvoriArtikle: TButton;
    btnDodajArtikl: TButton;
    btnUrediArtikl: TButton;
    btnDeaktivirajArtikl: TButton;
    btnReaktivirajArtikl: TButton;
    DataSourceArtikli: TDataSource;
    DBGridArtikli: TDBGrid;
    lblNaslovArtikli: TLabel;
    pnlFooter: TPanel;
    pnlAkcije: TPanel;
    SQLite3ConnectionArtikli: TSQLite3Connection;
    SQLQueryArtikli: TSQLQuery;
    SQLTransactionArtikli: TSQLTransaction;
    procedure btnDeaktivirajArtiklClick(Sender: TObject);
    procedure btnDodajArtiklClick(Sender: TObject);
    procedure btnOsvjeziArtikleClick(Sender: TObject);
    procedure btnReaktivirajArtiklClick(Sender: TObject);
    procedure btnUrediArtiklClick(Sender: TObject);
    procedure btnZatvoriArtikleClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
  private
    procedure PrilagodiRaspored;
    function OdaberiKategoriju(out ID: Integer): Boolean;
    function UrediArtiklProzor(var Naziv, CijenaTekst: string;
      out KategorijaID: Integer; const Trenutna: string): Boolean;
  public
    procedure UcitajArtikle(const PutanjaBaze: string);
  end;

var
  frmArtikli: TfrmArtikli;

implementation

{$R *.lfm}

procedure TfrmArtikli.UcitajArtikle(const PutanjaBaze: string);
begin
  if not FileExists(PutanjaBaze) then
    raise Exception.Create('SQLite baza nije pronadjena!');

  SQLQueryArtikli.Close;

  if SQLTransactionArtikli.Active then
    SQLTransactionArtikli.Rollback;

  SQLite3ConnectionArtikli.DatabaseName := PutanjaBaze;

  if not SQLite3ConnectionArtikli.Connected then
    SQLite3ConnectionArtikli.Open;

  SQLQueryArtikli.SQL.Text :=
    'SELECT ' +
    'a.artikl_id AS ID, ' +
    'a.sifra AS Sifra, ' +
    'a.naziv AS Artikl, ' +
    'k.naziv AS Kategorija, ' +
    'printf(''%.2f'', a.cijena_neto_centi / 100.0) ' +
    'AS Cijena_EUR, ' +
    'COALESCE(z.kolicina, 0) AS Zaliha, ' +
    'CASE WHEN a.aktivan = 1 THEN ''DA'' ' +
    'ELSE ''NE'' END AS Aktivan ' +
    'FROM artikli a ' +
    'JOIN kategorije k ' +
    'ON a.kategorija_id = k.kategorija_id ' +
    'LEFT JOIN zalihe z ' +
    'ON a.artikl_id = z.artikl_id ' +
    'ORDER BY a.naziv';

  SQLQueryArtikli.Open;

  PrilagodiRaspored;
end;

procedure TfrmArtikli.FormCreate(Sender: TObject);
begin
  Constraints.MinWidth := 900;
  Constraints.MinHeight := 450;

  lblNaslovArtikli.Font.Size := 18;
  lblNaslovArtikli.Font.Style := [fsBold];

  DBGridArtikli.Font.Size := 11;
  DBGridArtikli.TitleFont.Size := 11;
  DBGridArtikli.DefaultRowHeight := 28;

  PrilagodiRaspored;
end;

procedure TfrmArtikli.FormResize(Sender: TObject);
begin
  PrilagodiRaspored;
end;

procedure TfrmArtikli.PrilagodiRaspored;
var
  Gumbi: array[0..5] of TButton;
  i, W, H, S, X, R, U: Integer;
  F: string;
begin
  if not Assigned(DBGridArtikli) or
     not Assigned(lblNaslovArtikli) or
     not Assigned(btnZatvoriArtikle) then
    Exit;

  W := ClientWidth;
  H := ClientHeight;

  if (W < 300) or (H < 200) then
    Exit;

  { Naslov }
  lblNaslovArtikli.Left :=
    (W - lblNaslovArtikli.Width) div 2;

  lblNaslovArtikli.Top := 15;

  { Tablica }
  DBGridArtikli.SetBounds(
    20,
    70,
    W - 40,
    H - 145
  );

  { Donji gumbi }
  Gumbi[0] := btnOsvjeziArtikle;
  Gumbi[1] := btnDodajArtikl;
  Gumbi[2] := btnUrediArtikl;
  Gumbi[3] := btnDeaktivirajArtikl;
  Gumbi[4] := btnReaktivirajArtikl;
  Gumbi[5] := btnZatvoriArtikle;

  S := (W - 90) div 6;
  X := 20;

  for i := 0 to 5 do
  begin
    if Assigned(Gumbi[i]) then
    begin
      Gumbi[i].Font.Size := 10;

      Gumbi[i].SetBounds(
        X,
        H - 55,
        S,
        35
      );
    end;

    Inc(X, S + 10);
  end;

  { Prilagodba sirine stupaca }
  U := DBGridArtikli.ClientWidth - 35;

  if U < 650 then
    U := 650;

  R := U - 50 - 90 - 105 - 70 - 70;

  for i := 0 to DBGridArtikli.Columns.Count - 1 do
  begin
    F := LowerCase(
      DBGridArtikli.Columns[i].FieldName
    );

    if F = 'id' then
      DBGridArtikli.Columns[i].Width := 50

    else if F = 'sifra' then
      DBGridArtikli.Columns[i].Width := 90

    else if F = 'artikl' then
      DBGridArtikli.Columns[i].Width :=
        R * 65 div 100

    else if F = 'kategorija' then
      DBGridArtikli.Columns[i].Width :=
        R - R * 65 div 100

    else if F = 'cijena_eur' then
      DBGridArtikli.Columns[i].Width := 105

    else if F = 'zaliha' then
      DBGridArtikli.Columns[i].Width := 70

    else if F = 'aktivan' then
      DBGridArtikli.Columns[i].Width := 70;
  end;
end;

function TfrmArtikli.OdaberiKategoriju(
  out ID: Integer): Boolean;
var
  D: TForm;
  C: TComboBox;
  B: TButton;
  L: TLabel;
  Q: TSQLQuery;
begin
  Result := False;
  ID := 0;

  D := TForm.CreateNew(Self);

  try
    D.Caption := 'Odabir kategorije';
    D.Position := poScreenCenter;
    D.BorderStyle := bsDialog;
    D.ClientWidth := 380;
    D.ClientHeight := 145;

    { Naslov }
    L := TLabel.Create(D);
    L.Parent := D;
    L.Caption := 'Odaberite kategoriju artikla:';
    L.SetBounds(20, 15, 340, 25);

    { Padajuci izbornik }
    C := TComboBox.Create(D);
    C.Parent := D;
    C.Style := csDropDownList;
    C.SetBounds(20, 45, 340, 30);

    { Ucitavanje kategorija iz baze }
    Q := TSQLQuery.Create(nil);

    try
      Q.Database := SQLite3ConnectionArtikli;
      Q.Transaction := SQLTransactionArtikli;

      Q.SQL.Text :=
        'SELECT kategorija_id, naziv ' +
        'FROM kategorije ' +
        'WHERE aktivna = 1 ' +
        'ORDER BY naziv';

      Q.Open;

      while not Q.EOF do
      begin
        C.Items.AddObject(
          Q.FieldByName('naziv').AsString,
          TObject(
            PtrInt(
              Q.FieldByName('kategorija_id').AsInteger
            )
          )
        );

        Q.Next;
      end;

    finally
      Q.Free;
    end;

    if C.Items.Count = 0 then
    begin
      ShowMessage('Nema aktivnih kategorija!');
      Exit;
    end;

    C.ItemIndex := 0;

    { Gumb Potvrdi }
    B := TButton.Create(D);
    B.Parent := D;
    B.Caption := 'Potvrdi';
    B.SetBounds(155, 95, 95, 30);
    B.ModalResult := mrOk;
    B.Default := True;

    { Gumb Odustani }
    B := TButton.Create(D);
    B.Parent := D;
    B.Caption := 'Odustani';
    B.SetBounds(265, 95, 95, 30);
    B.ModalResult := mrCancel;
    B.Cancel := True;

    if (D.ShowModal = mrOk) and
       (C.ItemIndex >= 0) then
    begin
      ID := PtrInt(
        C.Items.Objects[C.ItemIndex]
      );

      Result := True;
    end;

  finally
    D.Free;
  end;
end;

function TfrmArtikli.UrediArtiklProzor(var Naziv, CijenaTekst: string;
  out KategorijaID: Integer; const Trenutna: string): Boolean;
var
  D: TForm;
  L: TLabel;
  ENaziv, ECijena: TEdit;
  C: TComboBox;
  B: TButton;
  Q: TSQLQuery;
begin
  Result := False;
  KategorijaID := 0;

  D := TForm.CreateNew(Self);

  try
    D.Caption := 'Uredi artikl';
    D.Position := poScreenCenter;
    D.BorderStyle := bsDialog;
    D.ClientWidth := 460;
    D.ClientHeight := 250;

    { Naziv artikla }
    L := TLabel.Create(D);
    L.Parent := D;
    L.Caption := 'Naziv artikla:';
    L.SetBounds(20, 15, 420, 20);

    ENaziv := TEdit.Create(D);
    ENaziv.Parent := D;
    ENaziv.SetBounds(20, 37, 420, 28);
    ENaziv.Text := Naziv;

    { Kategorija - padajuci izbornik }
    L := TLabel.Create(D);
    L.Parent := D;
    L.Caption := 'Kategorija:';
    L.SetBounds(20, 75, 420, 20);

    C := TComboBox.Create(D);
    C.Parent := D;
    C.Style := csDropDownList;
    C.SetBounds(20, 97, 420, 28);

    { Nova cijena }
    L := TLabel.Create(D);
    L.Parent := D;
    L.Caption := 'Nova neto cijena u centima (prazno = bez promjene):';
    L.SetBounds(20, 135, 420, 20);

    ECijena := TEdit.Create(D);
    ECijena.Parent := D;
    ECijena.SetBounds(20, 157, 420, 28);
    ECijena.Text := CijenaTekst;

    { Ucitavanje kategorija iz baze }
    Q := TSQLQuery.Create(nil);

    try
      Q.Database := SQLite3ConnectionArtikli;
      Q.Transaction := SQLTransactionArtikli;

      Q.SQL.Text :=
        'SELECT kategorija_id, naziv ' +
        'FROM kategorije ' +
        'WHERE aktivna = 1 ' +
        'ORDER BY naziv';

      Q.Open;

      while not Q.EOF do
      begin
        C.Items.AddObject(
          Q.FieldByName('naziv').AsString,
          TObject(
            PtrInt(
              Q.FieldByName('kategorija_id').AsInteger
            )
          )
        );

        Q.Next;
      end;

    finally
      Q.Free;
    end;

    if C.Items.Count = 0 then
    begin
      ShowMessage('Nema aktivnih kategorija!');
      Exit;
    end;

    { Unaprijed odaberi trenutnu kategoriju artikla }
    C.ItemIndex := C.Items.IndexOf(Trenutna);

    if C.ItemIndex < 0 then
      C.ItemIndex := 0;

    { Gumb Spremi }
    B := TButton.Create(D);
    B.Parent := D;
    B.Caption := 'Spremi';
    B.SetBounds(240, 205, 95, 30);
    B.ModalResult := mrOk;
    B.Default := True;

    { Gumb Odustani }
    B := TButton.Create(D);
    B.Parent := D;
    B.Caption := 'Odustani';
    B.SetBounds(345, 205, 95, 30);
    B.ModalResult := mrCancel;
    B.Cancel := True;

    if (D.ShowModal = mrOk) and
       (C.ItemIndex >= 0) then
    begin
      Naziv := ENaziv.Text;
      CijenaTekst := ECijena.Text;
      KategorijaID := PtrInt(
        C.Items.Objects[C.ItemIndex]
      );

      Result := True;
    end;

  finally
    D.Free;
  end;
end;

procedure TfrmArtikli.btnOsvjeziArtikleClick(Sender: TObject);
begin
  try
    UcitajArtikle(
      SQLite3ConnectionArtikli.DatabaseName
    );

  except
    on E: Exception do
      ShowMessage('Greska: ' + E.Message);
  end;
end;

procedure TfrmArtikli.btnUrediArtiklClick(Sender: TObject);
var
  ID, Cijena, KategorijaID: Integer;
  P: array[0..1] of string;
  PromijeniCijenu: Boolean;
  Q: TSQLQuery;
begin
  { Provjera odabranog artikla }
  if not SQLQueryArtikli.Active then
  begin
    ShowMessage('Podaci nisu ucitani!');
    Exit;
  end;

  if SQLQueryArtikli.IsEmpty then
  begin
    ShowMessage('Prvo odaberi artikl!');
    Exit;
  end;

  ID := SQLQueryArtikli.FieldByName('ID').AsInteger;

  P[0] :=
    SQLQueryArtikli.FieldByName('Artikl').AsString;

  P[1] := '';

  { Unos novih podataka - naziv, kategorija i cijena u jednom prozoru }
  try
    if not UrediArtiklProzor(
      P[0], P[1], KategorijaID,
      SQLQueryArtikli.FieldByName('Kategorija').AsString
    ) then
      Exit;

  except
    on E: Exception do
    begin
      ShowMessage('Greska: ' + E.Message);
      Exit;
    end;
  end;

  if Trim(P[0]) = '' then
  begin
    ShowMessage('Naziv artikla ne smije biti prazan!');
    Exit;
  end;

  PromijeniCijenu := Trim(P[1]) <> '';

  if PromijeniCijenu then
  begin
    if not TryStrToInt(Trim(P[1]), Cijena) then
    begin
      ShowMessage('Cijena mora biti cijeli broj centi!');
      Exit;
    end;

    if Cijena < 0 then
    begin
      ShowMessage('Cijena ne smije biti negativna!');
      Exit;
    end;
  end;

  try
    SQLQueryArtikli.Close;

    if SQLTransactionArtikli.Active then
      SQLTransactionArtikli.Rollback;

    SQLTransactionArtikli.StartTransaction;

    Q := TSQLQuery.Create(nil);

    try
      Q.Database := SQLite3ConnectionArtikli;
      Q.Transaction := SQLTransactionArtikli;

      if PromijeniCijenu then
        Q.SQL.Text :=
          'UPDATE artikli SET naziv = :naziv, ' +
          'kategorija_id = :kat, ' +
          'cijena_neto_centi = :cijena ' +
          'WHERE artikl_id = :id'
      else
        Q.SQL.Text :=
          'UPDATE artikli SET naziv = :naziv, ' +
          'kategorija_id = :kat ' +
          'WHERE artikl_id = :id';

      Q.ParamByName('naziv').AsString := Trim(P[0]);
      Q.ParamByName('kat').AsInteger := KategorijaID;
      Q.ParamByName('id').AsInteger := ID;

      if PromijeniCijenu then
        Q.ParamByName('cijena').AsInteger := Cijena;

      Q.ExecSQL;

      if Q.RowsAffected <> 1 then
        raise Exception.Create('Artikl nije pronadjen.');

    finally
      Q.Free;
    end;

    SQLTransactionArtikli.Commit;

    ShowMessage('Artikl je uspjesno uredjen!');

  except
    on E: Exception do
    begin
      if SQLTransactionArtikli.Active then
        SQLTransactionArtikli.Rollback;

      ShowMessage('Greska: ' + E.Message);
    end;
  end;

  { Osvjezavanje tablice }
  try
    UcitajArtikle(
      SQLite3ConnectionArtikli.DatabaseName
    );

  except
    on E: Exception do
      ShowMessage('Greska pri osvjezavanju: ' + E.Message);
  end;
end;

procedure TfrmArtikli.btnDodajArtiklClick(Sender: TObject);
var
  P: array[0..5] of string;
  Cijena, PDV, Kolicina, Minimum, KategorijaID: Integer;
  Q: TSQLQuery;
begin
  if not SQLQueryArtikli.Active then
  begin
    ShowMessage('Podaci nisu ucitani!');
    Exit;
  end;

  { Odabir kategorije iz padajuceg izbornika }
  try
    if not OdaberiKategoriju(KategorijaID) then
      Exit;

  except
    on E: Exception do
    begin
      ShowMessage('Greska: ' + E.Message);
      Exit;
    end;
  end;

  { Pocetne vrijednosti }
  P[0] := '';
  P[1] := '';
  P[2] := '500';
  P[3] := '25';
  P[4] := '10';
  P[5] := '3';

  if not InputQuery(
    'Novi artikl',
    ['Sifra artikla',
     'Naziv artikla',
     'Neto cijena u centima',
     'PDV (%)',
     'Pocetna kolicina',
     'Minimalna kolicina'],
    P
  ) then
    Exit;

  { Provjera obaveznih podataka }
  if (Trim(P[0]) = '') or
     (Trim(P[1]) = '') then
  begin
    ShowMessage('Sifra i naziv su obavezni!');
    Exit;
  end;

  { Provjera brojcanih vrijednosti }
  if (not TryStrToInt(P[2], Cijena)) or
     (not TryStrToInt(P[3], PDV)) or
     (not TryStrToInt(P[4], Kolicina)) or
     (not TryStrToInt(P[5], Minimum)) then
  begin
    ShowMessage('Unesi ispravne brojeve!');
    Exit;
  end;

  if (Cijena < 0) or
     (PDV < 0) or
     (PDV > 100) or
     (Kolicina < 0) or
     (Minimum < 0) then
  begin
    ShowMessage(
      'Brojevi ne smiju biti negativni, ' +
      'a PDV mora biti izmedju 0 i 100!'
    );

    Exit;
  end;

  try
    SQLQueryArtikli.Close;

    if SQLTransactionArtikli.Active then
      SQLTransactionArtikli.Rollback;

    SQLTransactionArtikli.StartTransaction;

    Q := TSQLQuery.Create(nil);

    try
      Q.Database := SQLite3ConnectionArtikli;
      Q.Transaction := SQLTransactionArtikli;

      { Dodavanje artikla }
      Q.SQL.Text :=
        'INSERT INTO artikli ' +
        '(sifra, naziv, kategorija_id, ' +
        'cijena_neto_centi, pdv_postotak, aktivan) ' +
        'SELECT :sifra, :naziv, kategorija_id, ' +
        ':cijena, :pdv, 1 ' +
        'FROM kategorije ' +
        'WHERE kategorija_id = :kat ' +
        'AND aktivna = 1';

      Q.ParamByName('sifra').AsString := Trim(P[0]);
      Q.ParamByName('naziv').AsString := Trim(P[1]);
      Q.ParamByName('kat').AsInteger := KategorijaID;
      Q.ParamByName('cijena').AsInteger := Cijena;
      Q.ParamByName('pdv').AsInteger := PDV;

      Q.ExecSQL;

      if Q.RowsAffected <> 1 then
        raise Exception.Create(
          'Kategorija nije pronadjena ili nije aktivna.'
        );

      { Dodavanje pocetne zalihe }
      Q.SQL.Text :=
        'INSERT INTO zalihe ' +
        '(artikl_id, kolicina, minimalna_kolicina) ' +
        'VALUES (last_insert_rowid(), :kol, :min)';

      Q.ParamByName('kol').AsInteger := Kolicina;
      Q.ParamByName('min').AsInteger := Minimum;

      Q.ExecSQL;

      SQLTransactionArtikli.Commit;

    finally
      Q.Free;
    end;

    ShowMessage('Artikl uspjesno dodan!');

  except
    on E: Exception do
    begin
      if SQLTransactionArtikli.Active then
        SQLTransactionArtikli.Rollback;

      ShowMessage('Greska: ' + E.Message);
    end;
  end;

  { Osvjezavanje tablice }
  try
    UcitajArtikle(
      SQLite3ConnectionArtikli.DatabaseName
    );

  except
    on E: Exception do
      ShowMessage('Greska pri osvjezavanju: ' + E.Message);
  end;
end;

procedure TfrmArtikli.btnDeaktivirajArtiklClick(Sender: TObject);
var
  ID: Integer;
  Naziv: string;
  Q: TSQLQuery;
begin
  { Provjera odabranog artikla }
  if not SQLQueryArtikli.Active then
  begin
    ShowMessage('Podaci nisu ucitani!');
    Exit;
  end;

  if SQLQueryArtikli.IsEmpty then
  begin
    ShowMessage('Prvo odaberi artikl!');
    Exit;
  end;

  if SQLQueryArtikli.FieldByName('Aktivan').AsString = 'NE' then
  begin
    ShowMessage('Ovaj artikl je vec deaktiviran!');
    Exit;
  end;

  ID :=
    SQLQueryArtikli.FieldByName('ID').AsInteger;

  Naziv :=
    SQLQueryArtikli.FieldByName('Artikl').AsString;

  { Potvrda administratora }
  if MessageDlg(
    'Zelis li deaktivirati artikl "' + Naziv + '"?',
    mtConfirmation,
    [mbYes, mbNo],
    0
  ) <> mrYes then
    Exit;

  try
    SQLQueryArtikli.Close;

    if SQLTransactionArtikli.Active then
      SQLTransactionArtikli.Rollback;

    SQLTransactionArtikli.StartTransaction;

    Q := TSQLQuery.Create(nil);

    try
      Q.Database := SQLite3ConnectionArtikli;
      Q.Transaction := SQLTransactionArtikli;

      Q.SQL.Text :=
        'UPDATE artikli ' +
        'SET aktivan = 0 ' +
        'WHERE artikl_id = :id AND aktivan = 1';

      Q.ParamByName('id').AsInteger := ID;

      Q.ExecSQL;

      if Q.RowsAffected <> 1 then
        raise Exception.Create(
          'Artikl nije pronadjen ili je vec deaktiviran.'
        );

    finally
      Q.Free;
    end;

    SQLTransactionArtikli.Commit;

    ShowMessage('Artikl je uspjesno deaktiviran!');

  except
    on E: Exception do
    begin
      if SQLTransactionArtikli.Active then
        SQLTransactionArtikli.Rollback;

      ShowMessage('Greska: ' + E.Message);
    end;
  end;

  { Osvjezavanje tablice }
  try
    UcitajArtikle(
      SQLite3ConnectionArtikli.DatabaseName
    );

  except
    on E: Exception do
      ShowMessage('Greska pri osvjezavanju: ' + E.Message);
  end;
end;

procedure TfrmArtikli.btnReaktivirajArtiklClick(Sender: TObject);
var
  ID: Integer;
  Naziv: string;
  Q: TSQLQuery;
begin
  { Provjera odabranog artikla }
  if not SQLQueryArtikli.Active then
  begin
    ShowMessage('Podaci nisu ucitani!');
    Exit;
  end;

  if SQLQueryArtikli.IsEmpty then
  begin
    ShowMessage('Prvo odaberi artikl!');
    Exit;
  end;

  if SQLQueryArtikli.FieldByName('Aktivan').AsString = 'DA' then
  begin
    ShowMessage('Ovaj artikl je vec aktivan!');
    Exit;
  end;

  ID :=
    SQLQueryArtikli.FieldByName('ID').AsInteger;

  Naziv :=
    SQLQueryArtikli.FieldByName('Artikl').AsString;

  { Potvrda administratora }
  if MessageDlg(
    'Zelis li ponovno aktivirati artikl "' + Naziv + '"?',
    mtConfirmation,
    [mbYes, mbNo],
    0
  ) <> mrYes then
    Exit;

  try
    SQLQueryArtikli.Close;

    if SQLTransactionArtikli.Active then
      SQLTransactionArtikli.Rollback;

    SQLTransactionArtikli.StartTransaction;

    Q := TSQLQuery.Create(nil);

    try
      Q.Database := SQLite3ConnectionArtikli;
      Q.Transaction := SQLTransactionArtikli;

      Q.SQL.Text :=
        'UPDATE artikli ' +
        'SET aktivan = 1 ' +
        'WHERE artikl_id = :id AND aktivan = 0';

      Q.ParamByName('id').AsInteger := ID;

      Q.ExecSQL;

      if Q.RowsAffected <> 1 then
        raise Exception.Create(
          'Artikl nije pronadjen ili je vec aktivan.'
        );

    finally
      Q.Free;
    end;

    SQLTransactionArtikli.Commit;

    ShowMessage('Artikl je ponovno aktiviran!');

  except
    on E: Exception do
    begin
      if SQLTransactionArtikli.Active then
        SQLTransactionArtikli.Rollback;

      ShowMessage('Greska: ' + E.Message);
    end;
  end;

  { Osvjezavanje tablice }
  try
    UcitajArtikle(
      SQLite3ConnectionArtikli.DatabaseName
    );

  except
    on E: Exception do
      ShowMessage('Greska pri osvjezavanju: ' + E.Message);
  end;
end;

procedure TfrmArtikli.btnZatvoriArtikleClick(Sender: TObject);
begin
  Close;
end;

end.
