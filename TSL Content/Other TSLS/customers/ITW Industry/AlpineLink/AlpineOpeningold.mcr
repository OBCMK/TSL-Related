#Version 8
#BeginDescription
TSL used to export wall data to Alpine's Layout program


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
if ( _bOnInsert )
{
	EntPLine pl = getEntPLine( T( "select polyline to create opening" ) );

	PropString strPlateGauge( 1, "StairWell", T( "|Type|") );

	showDialog();

	Display disp(-1);

	disp.draw( pl.getPLine() );

	return;
}

	

#End
#BeginThumbnail



















#End
