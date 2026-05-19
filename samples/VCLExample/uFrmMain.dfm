object frmMain: TfrmMain
  Left = 0
  Top = 0
  Caption = 'Firebird FireDAC Helper - VCL Example'
  ClientHeight = 360
  ClientWidth = 640
  Position = poScreenCenter
  TextHeight = 15
  object btnTestarConexao: TButton
    Left = 16
    Top = 16
    Width = 130
    Height = 32
    Caption = 'Testar conexão'
    TabOrder = 0
    OnClick = btnTestarConexaoClick
  end
  object btnListarTabelas: TButton
    Left = 152
    Top = 16
    Width = 130
    Height = 32
    Caption = 'Listar tabelas'
    TabOrder = 1
    OnClick = btnListarTabelasClick
  end
  object MemoLog: TMemo
    Left = 16
    Top = 64
    Width = 608
    Height = 280
    ScrollBars = ssVertical
    TabOrder = 2
  end
end
