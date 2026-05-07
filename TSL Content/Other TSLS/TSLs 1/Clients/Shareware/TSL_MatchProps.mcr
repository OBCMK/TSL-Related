#Version 7
#BeginDescription
-------This TSL allows the user to "Match Properties" from a source TSL to multple other instances.

V1.0 _ 18FEB2008__Concept and release

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>

-------This TSL allows the user to "Match Properties" from a source TSL to multple
 other instances.

V1.0 _ 18FEB2008__Concept and release, thanks to Brian @ New Energy Works

                                                       cc@hsb-cad.com
<>--<>--<>--<>--<>--<>--<>--<>_____  craigcad.us  _____<>--<>--<>--<>--<>--<>--<>--<>
*/


if (_bOnInsert) {
	
	TslInst tslBase= getTslInst( T("Select Parent TSL") ) ;
	String stBase = tslBase.scriptName();
	Entity ents[0];
	
	PrEntity ssS( "\n" + T("Select TSLs or return for all"),TslInst());
	if (ssS.go() ){
	       		      
		ents = ssS.set();
		
		//If the user has selected nothing then collect all TSLs in dwg       
		if ( ents.length() == 0 ) { 
			Group gp ;           
			ents =  gp.collectEntities( 1, tslBase, _kModelSpace ) ;
		}
	}
		       
	for (int i = 0; i < ents.length(); i++ ) {
		TslInst tslLoop = (TslInst)ents[i] ;
		String stName = tslLoop.scriptName() ;
				
		if ( tslLoop.bIsValid() && stName == stBase )  {
			for ( int j=0; j<20; j++) {//__Change 20 here if you have more than 20 properties.
				int iBase = tslBase.propInt(j) ;
				double dBase = tslBase.propDouble(j) ;
				String stBase = tslBase.propString(j) ;
				tslLoop.setPropInt( j, iBase ) ;
				tslLoop.setPropDouble( j, dBase ) ;
				tslLoop.setPropString( j, stBase ) ;
			}
		}
	}
	eraseInstance();
	return;
}

eraseInstance();
return;

#End
#BeginThumbnail


#End
