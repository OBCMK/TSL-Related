#Version 8
#BeginDescription


























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
if ( _bOnInsert )
{

	String Taglist[] = {	T("Other"),	T("TFI"), T("FFI"), T("IFI"), T("LUI"), T("U"),  T("HW"), T("MHE"), T("MHI"), T("UZ"), T("FAS"), T("ABR"), T("LAB")		};
			
	String Colour[] = {	T("Red"),T("Orange"),T("Green"),T("Blue"),T("Yellow"),T("Magenta")		};
		int ColourN[] = { 1,40,3,5,50,6 					};
		
	PropString Namey (0, Taglist, T("Select Hanger")); 
		int Namez=Taglist.find(Namey);
				
	PropString Namex (1, "","Name/Size");
	 
	//PropString Tagx (2, "", "		Label (If Other)");
	//PropInt THeight (8, 70,T("Set the Text Height"));
	
	PropString NColour (7, Colour, T("Colour"));
		int ColourZ = ColourN[ Colour.find(NColour,0) ] ;
		
	String sGrpList[] = { T("00_Ground Floor"),T("01_First Floor"),T("02_Second Floor"),T("03_Third Floor"),T("04_Fourth Floor"),T("05_Fifth Floor"),T("10_Roof")		};
	PropString sGrpNm1 (3, sGrpList, T("House Level group name"));
		int sGrpNum1=sGrpList.find(sGrpNm1);
	
	String sGrpList2[] = {	T("Other"),T("Ancillaries"),T("Floor Cassettes"),T("Loose Floor")		};
	PropString sGrpNm2(4, sGrpList2, T("Floor Level group name"));
		int sGrpNum2=sGrpList2.find(sGrpNm2);
	PropString sGrpNmx (5, "",T("	Floor Level group name (if Other)"));
	
	//PropInt nColor (4,171,T("Set the Text Color"));
	PropInt nQty (6, 1, T("Quantity"));
	
	showDialog();
	
	PrEntity ssBeams( "select a set of beams to apply hanger");

	ssBeams.addAllowedClass( Beam());	

	Entity entHangerBeams[0];

	if ( ssBeams.go() )
	{
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssBeams.set(); 

		for ( int i = 0; i < ents.length(); i++ )
		{
			Beam eBeam = (Beam)ents[i];

			if ( eBeam .bIsValid() )
			{
	   			entHangerBeams.append( ents[i] );
			}
		}
	}

	PrEntity ssSupports( "select a hanger support/s at beam ends (max 2 )");

	Entity entSuppportBeams[0];

	if ( ssSupports.go() )
	{
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssSupports.set(); 

		for ( int i = 0; i < ents.length(); i++ )
		{
			Beam eBeam = (Beam)ents[i];

			if ( eBeam .bIsValid() )
			{
	   			entSuppportBeams.append( ents[i] );
			}
		}
	}

	String strScriptName = "Flight-HangerSymbol";
	
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);

	Map mapTsl;
	mapTsl.setString("Namex", Namex );
	mapTsl.setString("Namey", Namey);
	mapTsl.setString("NColour", NColour );
	mapTsl.setString("sGrpNm1", sGrpNm1 );
	mapTsl.setString("sGrpNm2", sGrpNm2 );
	mapTsl.setString("sGrpNmx", sGrpNmx );
	mapTsl.setInt("nQty", nQty );

	for ( int i = 0; i < entHangerBeams.length(); i++ )
	{
		Beam eBeam = (Beam )entHangerBeams[i];

		if ( eBeam.bIsValid() )
		{
			Beam lstBeams[0];
			GenBeam egenbeam = (GenBeam)eBeam;
			Point3d ptStart = egenbeam.ptCen() - ( egenbeam.vecX() *  egenbeam.dL() / 2.0 ); 
			Point3d ptEnd = egenbeam.ptCen() + ( egenbeam.vecX() *  egenbeam.dL() / 2.0 ); 

			lstBeams.append( eBeam);

			for ( int i = 0; i < entSuppportBeams.length(); i++ )
			{
				Beam eSupportBeam = (Beam )entSuppportBeams[i];
		
				if ( eSupportBeam .bIsValid() )
				{
					GenBeam egensupportbeam = (GenBeam)eSupportBeam;
					Line supportline( ptStart - ( egenbeam.vecX() *  eSupportBeam.dW() ), ptEnd + ( egenbeam.vecX() *  eSupportBeam.dW() ) );

					LineBeamIntersect  lbIntersect(  egenbeam.ptCen(), egenbeam.vecX(), eSupportBeam );
	
					// Which end of this beam is the support beam on.
					if  ( lbIntersect.bHasContact()  )
					{
						Point3d aPts[] = egensupportbeam.envelopeBody().intersectPoints( supportline );
							
						if ( aPts.length()  > 0 )
						{
							int nFound = 0;
							Point3d pt1 = lbIntersect.pt1(); 
							int nVecSign = 1;
							
							for ( int j = 0; j < aPts.length(); j++ )
							{
								if ( (aPts[j] - ptStart ).length() < 1.0 ||  (aPts[j] - ptEnd ).length() < 1.0 )
								{
									nFound = 1;
									break;
								}
							}
 
							if ( nFound == 1 )
							{
								if (  abs( ( pt1 - ptStart ).length() ) > abs( ( pt1 - ptEnd ).length() ) )
								{
									 nVecSign = -1;
								}
										
								mapTsl.setPoint3d("ptOrg", pt1 );
								mapTsl.setVector3d("vecX", nVecSign * egenbeam.vecX());
								mapTsl.setVector3d("vecY", egenbeam.vecY());
								mapTsl.setVector3d("vecZ", egenbeam.vecZ());
					
								TslInst tsl;
								tsl.dbCreate( strScriptName,  vecUcsX, vecUcsY, lstBeams, _Entity, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
							}
						}
					}
				}
			}
		}
	}

	eraseInstance();
	return;
}








#End
#BeginThumbnail


























#End
