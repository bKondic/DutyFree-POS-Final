unit uDodajLet;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  DateTimePicker, SQLDB;

type

  { TfrmDodajLet }

  TfrmDodajLet = class(TForm)
    btnOdustani: TButton;
    btnSpremi: TButton;
    cbDrzava: TComboBox;
    cbPolaziste: TComboBox;
    cbOdrediste: TComboBox;
    dtpDatum: TDateTimePicker;
    dtpVrijeme: TDateTimePicker;
    edtBrojLeta: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    procedure btnSpremiClick(Sender: TObject);
    procedure Label2Click(Sender: TObject);
  private

  public
    procedure Pripremi(Conn: TSQLConnection; Trans: TSQLTransaction);
    function SifraDrzave: string;
  end;

var
  frmDodajLet: TfrmDodajLet;

implementation

{$R *.lfm}

{ TfrmDodajLet }

procedure TfrmDodajLet.Pripremi(Conn: TSQLConnection; Trans: TSQLTransaction);
var
  Q: TSQLQuery;
begin
  edtBrojLeta.Clear;
  cbPolaziste.Clear;
  cbOdrediste.Clear;
  cbDrzava.Clear;
  dtpDatum.Date := Date + 7;
  dtpDatum.MinDate := Date;
  dtpVrijeme.Time := EncodeTime(10, 0, 0, 0);

  Q := TSQLQuery.Create(nil);
  try
    Q.DataBase := Conn;
    Q.Transaction := Trans;

    // aerodromi koji vec postoje u letovima
    Q.SQL.Text := 'SELECT polaziste AS kod FROM letovi ' +
                  'UNION SELECT odrediste FROM letovi ORDER BY kod';
    Q.Open;
    while not Q.EOF do
    begin
      cbPolaziste.Items.Add(Q.FieldByName('kod').AsString);
      cbOdrediste.Items.Add(Q.FieldByName('kod').AsString);
      Q.Next;
    end;
    Q.Close;

    // drzave, prikaz: "Hrvatska (HR)"
    Q.SQL.Text := 'SELECT sifra, naziv FROM drzave ORDER BY naziv';
    Q.Open;
    while not Q.EOF do
    begin
      cbDrzava.Items.Add(Q.FieldByName('naziv').AsString + ' (' +
                         Q.FieldByName('sifra').AsString + ')');
      Q.Next;
    end;
    Q.Close;
  finally
    Q.Free;
  end;

  cbPolaziste.Text := 'ZAG';
end;

function TfrmDodajLet.SifraDrzave: string;
var
  s: string;
  p: Integer;
begin
  s := cbDrzava.Text;
  p := LastDelimiter('(', s);
  Result := Copy(s, p + 1, Length(s) - p - 1);
end;

procedure TfrmDodajLet.btnSpremiClick(Sender: TObject);
begin
  if (Trim(edtBrojLeta.Text) = '') or
     (Length(Trim(cbPolaziste.Text)) <> 3) or
     (Length(Trim(cbOdrediste.Text)) <> 3) or
     (cbDrzava.ItemIndex < 0) then
  begin
    ShowMessage('Popunite sva polja. Polaziste i odrediste imaju 3 slova.');
    ModalResult := mrNone;
  end
  else if Trunc(dtpDatum.Date) + Frac(dtpVrijeme.Time) < Now then
  begin
    ShowMessage('Odabrani datum i vrijeme polaska nisu moguci.');
    ModalResult := mrNone;
  end;
end;

procedure TfrmDodajLet.Label2Click(Sender: TObject);
begin
end;

end.
