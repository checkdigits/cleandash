unit helpers.imagehandler;

interface
uses
  System.Classes,
  System.SysUtils,
  Web.HTTPApp,
  VCL.Graphics;

type

  TImageProvider = class
  private
    function GetMimeTypeFromFileName(const FileName: string): string;
  public
    constructor Create;
    destructor Destroy; override;
    function ReturnImageFromFile(const PFilename: string; PRequest: TWebRequest; PResponse: TWebResponse; var PHandled: Boolean; var PMessage: string): boolean;
    procedure ReturnImageFromGraphic(PGraphic: TGraphic; PRequest: TWebRequest; PResponse: TWebResponse; var PHandled: Boolean; var PMessage: string);
  end;
var
  ImageProvider: TImageProvider;

implementation
uses
  Vcl.Imaging.jpeg,
  Vcl.Imaging.GIFImg,
  Vcl.Imaging.pngimage,
  idglobalprotocols  // for the mimetype detection
  ;


{ TImageProvider }

constructor TImageProvider.Create;
begin
 inherited Create;

end;

destructor TImageProvider.Destroy;
begin
  inherited;
end;

function TImageProvider.GetMimeTypeFromFileName(const FileName: string): string;
var
  MimeTable: TIdMimeTable;
begin
  MimeTable := TIdMimeTable.Create;
  try
    Result := MimeTable.GetFileMIMEType(FileName);
  finally
    MimeTable.Free;
  end;
  if Result.IsEmpty then
    Result := 'application/octet-stream';
end;

function TImageProvider.ReturnImageFromFile(const PFilename: string; PRequest: TWebRequest; PResponse: TWebResponse; var PHandled: Boolean; var PMessage: string): boolean;
var
  LImageStream: TFileStream;
begin
  // Set the correct MIME type for the image
  PResponse.ContentType := GetMimeTypeFromFileName(PFilename);
  Result := False;
  // Create a file stream and assign it to the Response's ContentStream
  if FileExists(PFilename) then
    begin
      // This could actually be a memory stream...
      LImageStream := TFileStream.Create(PFilename, fmOpenRead or fmShareDenyNone);
      try
        PResponse.ContentStream := LImageStream; // The WebBroker manages the stream's lifetime/sending
        PResponse.SendResponse; // Explicitly send the response
        PMessage := 'Image request fulfilled';
        Result := True;
      except
        on E: Exception do
        begin
          // Handle potential errors which happen during reading the image
          LImageStream.Free; // Free the stream if an error occurs during creation/assignment
          PResponse.SendResponse; // Send a response even if an error occurred
          PMessage := 'Image request caused an error "' + E.Message + '"';
        end;
      end;
    end
  else
    begin
      // Handle the case where the file is not found (e.g., send a 404 error)
      PMessage := 'Image path not found: "' + PFilename + '"';
      PResponse.ContentStream := nil;
      PResponse.StatusCode := 404;
      PResponse.SendResponse;
      Result := True;
    end;
  PHandled := Result;
end;

procedure TImageProvider.ReturnImageFromGraphic(PGraphic: TGraphic; PRequest: TWebRequest; PResponse: TWebResponse; var PHandled: Boolean; var PMessage: string);
var
  MemStream: TMemoryStream;
begin
  MemStream := TMemoryStream.Create;
  try
    // We need to set the mime type for the content - there are a number of ways to do
    // do this, especially if you have a filename. There is a Windows API which can 'sniff'
    // the data and try to work out the mime type. You could also use the Indy libary to do
    // it. For this implementation we are only handling a few easy sub types, so we can
    // use a simple IF statement to work it out.
    if PGraphic is TJPEGImage then
      PResponse.ContentType := 'image/jpeg'
    else
    if PGraphic is TPngImage then
      PResponse.ContentType := 'image/png'
    else
    if PGraphic is TGIFImage then
      PResponse.ContentType := 'image/gif'
    else // We could not convert the unknown graphic to a JPG or something else here - but we simply ignore it
      begin
        PMessage := 'Unknown graphic type';
        exit;
      end;

    PGraphic.SaveToStream(MemStream);

    // Reset stream position to the beginning before sending
    MemStream.Position := 0;
    // Assign the stream to the response content stream
    PResponse.ContentStream := MemStream; // WebBroker takes ownership of the stream

    PMessage := 'Graphic created';
    // Note: The stream should not be freed here, unless there is an error; WebBroker manages its lifetime.
  except
    FreeAndNil(MemStream); // Free stream on error
    raise;
  end;
  PHandled := True; // Indicate that the request has been handledend;
end;

initialization
  ImageProvider := TImageProvider.Create;

finalization
  FreeAndNil(ImageProvider);

end.
