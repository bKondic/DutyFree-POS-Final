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
    procedure cbOdredisteChange(Sender: TObject);
  public
    procedure Pripremi(Conn: TSQLConnection; Trans: TSQLTransaction);
    function SifraDrzave: string;
    function KodOdredista: string;
  end;

var
  frmDodajLet: TfrmDodajLet;

implementation

{$R *.lfm}

{ TfrmDodajLet }

procedure TfrmDodajLet.Pripremi(Conn: TSQLConnection; Trans: TSQLTransaction);
var
  Q: TSQLQuery;
  Sifra, Naziv: string;
begin
  edtBrojLeta.Clear;
  cbPolaziste.Clear;
  cbOdrediste.Clear;
  cbDrzava.Clear;
  dtpDatum.Date := Date + 7;
  dtpDatum.MinDate := Date;
  dtpVrijeme.Time := EncodeTime(10, 0, 0, 0);

  { Polaziste je uvijek Zracna luka Franjo Tudman (ZAG) }
  cbPolaziste.Items.Add('ZAG');
  cbPolaziste.ItemIndex := 0;
  cbPolaziste.Enabled := False;

  { Odrediste se samo odabire s popisa, drzava se popunjava sama }
  cbOdrediste.Style := csDropDownList;
  cbOdrediste.CharCase := ecNormal;
  cbOdrediste.OnChange := @cbOdredisteChange;

  cbDrzava.CharCase := ecNormal;
  cbDrzava.Enabled := False;

  Q := TSQLQuery.Create(nil);
  try
    Q.DataBase := Conn;
    Q.Transaction := Trans;

    { Aerodromi iz tablice aerodromi, svaki uz svoju drzavu,
      prikaz npr. "CDG - Pariz, Francuska (FR)" }
    Q.SQL.Text :=
      'SELECT a.kod, a.grad, d.sifra, d.naziv ' +
      'FROM aerodromi a ' +
      'JOIN drzave d ON d.sifra = a.drzava_sifra ' +
      'WHERE a.kod <> ''ZAG'' ' +
      'ORDER BY d.naziv, a.grad';
    Q.Open;
    while not Q.EOF do
    begin
      Sifra := Q.FieldByName('sifra').AsString;
      Naziv := Q.FieldByName('naziv').AsString;

      cbOdrediste.Items.Add(Q.FieldByName('kod').AsString + ' - ' +
                            Q.FieldByName('grad').AsString + ', ' +
                            Naziv + ' (' + Sifra + ')');
      cbDrzava.Items.Add(Naziv + ' (' + Sifra + ')');

      Q.Next;
    end;
    Q.Close;
  finally
    Q.Free;
  end;
end;

procedure TfrmDodajLet.cbOdredisteChange(Sender: TObject);
begin
  { Oba popisa slozena su istim redom, pa je drzava na istom mjestu }
  cbDrzava.ItemIndex := cbOdrediste.ItemIndex;
end;

function TfrmDodajLet.SifraDrzave: string;
var
  s: string;
  p: Integer;
begin
  s := cbOdrediste.Text;                         // "CDG - Pariz, Francuska (FR)"
  p := LastDelimiter('(', s);
  Result := Copy(s, p + 1, Length(s) - p - 1);   // -> "FR"
end;

function TfrmDodajLet.KodOdredista: string;
begin
  Result := Copy(cbOdrediste.Text, 1, 3);        // -> "CDG"
end;

procedure TfrmDodajLet.btnSpremiClick(Sender: TObject);
begin
  if (Trim(edtBrojLeta.Text) = '') or
     (cbOdrediste.ItemIndex < 0) then
  begin
    ShowMessage('Upisite broj leta i odaberite odrediste.');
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
