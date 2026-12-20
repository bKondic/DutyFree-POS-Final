unit uAdmin;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, SQLite3Conn, SQLDB, Forms, Controls, Graphics, Dialogs,
  StdCtrls, ExtCtrls;

type

  { TfrmAdmin }

  TfrmAdmin = class(TForm)
    btnArtikli: TButton;
    btnDFC: TButton;
    btnLetoviPutnici: TButton;
    btnOdjava: TButton;
    btnOsvjezi: TButton;
    btnRacuni: TButton;
    btnZalihe: TButton;
    lblNaslovAdmin: TLabel;
    lblUkupnoPutnika: TLabel;
    lblUkupnoLetova: TLabel;
    lblUkupnoArtikala: TLabel;
    lblNiskeZaliheAdmin: TLabel;
    lblAerodromDFT: TLabel;
    pnlStatistika: TPanel;
    pnlIzbornik: TPanel;
    pnlFooter: TPanel;
    SQLite3ConnectionAdmin: TSQLite3Connection;
    SQLQueryAdmin: TSQLQuery;
    SQLTransactionAdmin: TSQLTransaction;
    procedure BevelRazdjelnikChangeBounds(Sender: TObject);
    procedure btnArtikliClick(Sender: TObject);
    procedure btnDFCClick(Sender: TObject);
    procedure btnLetoviPutniciClick(Sender: TObject);
    procedure btnOdjavaClick(Sender: TObject);
    procedure btnOsvjeziClick(Sender: TObject);
    procedure btnRacuniClick(Sender: TObject);
    procedure btnZaliheClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure lblAerodromDFTClick(Sender: TObject);
  private

  public
    procedure UcitajPregled(const PutanjaBaze: string);
  end;

var
  frmAdmin: TfrmAdmin;

implementation

uses
  uArtikli, uZalihe, uLetoviiPutnici, uDFC, uRacuni;

{$R *.lfm}


procedure TfrmAdmin.UcitajPregled(const PutanjaBaze: string);
begin
  SQLite3ConnectionAdmin.DatabaseName := PutanjaBaze;

  try
    if not FileExists(PutanjaBaze) then
      raise Exception.Create('Baza nije pronadjena!');

    if not SQLite3ConnectionAdmin.Connected then
      SQLite3ConnectionAdmin.Open;

    SQLQueryAdmin.Close;

    SQLQueryAdmin.SQL.Text :=
      'SELECT ' +
      '(SELECT COUNT(*) FROM putnici) AS broj_putnika, ' +
      '(SELECT COUNT(*) FROM letovi) AS broj_letova, ' +
      '(SELECT COUNT(*) FROM artikli WHERE aktivan = 1) ' +
      'AS broj_artikala, ' +
      '(SELECT COUNT(*) FROM v_niske_zalihe) ' +
      'AS broj_niskih_zaliha';

    SQLQueryAdmin.Open;

    lblUkupnoPutnika.Caption :=
      'Putnici: ' +
      SQLQueryAdmin.FieldByName('broj_putnika').AsString;

    lblUkupnoLetova.Caption :=
      'Letovi: ' +
      SQLQueryAdmin.FieldByName('broj_letova').AsString;

    lblUkupnoArtikala.Caption :=
      'Aktivni artikli: ' +
      SQLQueryAdmin.FieldByName('broj_artikala').AsString;

    lblNiskeZaliheAdmin.Caption :=
      'Niske zalihe: ' +
      SQLQueryAdmin.FieldByName('broj_niskih_zaliha').AsString;

  finally
    SQLQueryAdmin.Close;

    if SQLTransactionAdmin.Active then
      SQLTransactionAdmin.Rollback;

    if SQLite3ConnectionAdmin.Connected then
      SQLite3ConnectionAdmin.Close;
  end;
end;


{ TfrmAdmin }

procedure TfrmAdmin.FormCreate(Sender: TObject);
begin

end;

procedure TfrmAdmin.lblAerodromDFTClick(Sender: TObject);
begin

end;

procedure TfrmAdmin.btnOsvjeziClick(Sender: TObject);
begin
  try
    UcitajPregled(SQLite3ConnectionAdmin.DatabaseName);
  except
    on E: Exception do
      ShowMessage('Greska pri osvjezavanju: ' + E.Message);
  end;
end;

procedure TfrmAdmin.btnRacuniClick(Sender: TObject);
var
  ProzorRacuni: TfrmRacuni;
begin
  ProzorRacuni := TfrmRacuni.Create(Self);

  try
    try
      ProzorRacuni.UcitajRacune(
        SQLite3ConnectionAdmin.DatabaseName
      );

      ProzorRacuni.ShowModal;
    except
      on E: Exception do
        ShowMessage(
          'Greska pri otvaranju racuna: ' + E.Message
        );
    end;
  finally
    ProzorRacuni.Free;
  end;
end;

procedure TfrmAdmin.btnZaliheClick(Sender: TObject);
var
  ProzorZalihe: TfrmZalihe;
begin
  try
    ProzorZalihe := TfrmZalihe.Create(Self);

    try
      ProzorZalihe.UcitajZalihe(
        SQLite3ConnectionAdmin.DatabaseName
      );

      ProzorZalihe.ShowModal;
    finally
      ProzorZalihe.Free;
    end;

  except
    on E: Exception do
      ShowMessage('Greska pri otvaranju zaliha: ' +
        E.Message);
  end;
end;

procedure TfrmAdmin.btnOdjavaClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmAdmin.btnArtikliClick(Sender: TObject);
var
  ProzorArtikli: TfrmArtikli;
  begin
    ProzorArtikli := TfrmArtikli.Create(Self);

    try
      try
        ProzorArtikli.UcitajArtikle(
          SQLite3ConnectionAdmin.DatabaseName
        );

        ProzorArtikli.ShowModal;

      except
        on E: Exception do
          ShowMessage(
            'Greska pri otvaranju artikala: ' +
            E.Message
          );
      end;

    finally
      ProzorArtikli.Free;
    end;
end;

procedure TfrmAdmin.BevelRazdjelnikChangeBounds(Sender: TObject);
begin

end;

procedure TfrmAdmin.btnDFCClick(Sender: TObject);
var
  ProzorDFC: TfrmDFC;
begin
  ProzorDFC := TfrmDFC.Create(Self);

  try
    ProzorDFC.UcitajDFC(
      SQLite3ConnectionAdmin.DatabaseName
    );

    ProzorDFC.ShowModal;

  finally
    ProzorDFC.Free;
  end;
end;

procedure TfrmAdmin.btnLetoviPutniciClick(Sender: TObject);
var
  ProzorLP: TfrmLetoviPutnici;
begin
  ProzorLP := TfrmLetoviPutnici.Create(Self);

  try
    ProzorLP.UcitajLetovePutnike(
      SQLite3ConnectionAdmin.DatabaseName
    );

    ProzorLP.ShowModal;

  finally
    ProzorLP.Free;
  end;
end;

end.

