#Version 8
#BeginDescription


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
	Unit(1,"mm");

	Vector3d trussXVector(_Map.getDouble("XV_X"),_Map.getDouble("XV_Y"),_Map.getDouble("XV_Z"));
	Vector3d trussYVector(_Map.getDouble("YV_X"),_Map.getDouble("YV_Y"),_Map.getDouble("YV_Z"));

	int bIsHanger = _Map.getInt("IsHanger");
	String strLeftorRight = _Map.getString("HangerSide");
	Vector3d trussZVector = -trussXVector.crossProduct( trussYVector );

	// If no vectors definded in map then we are using the new modelmap. Vector are in the coord sys.
	if ( _Map.getDouble("XV_X") == 0.0 &&_Map.getDouble("XV_Y") == 0.0 && _Map.getDouble("XV_Z") == 0.0 )
	{
		CoordSys coord = _ThisInst.coordSys();

		trussXVector = -coord.vecX();
		trussZVector = coord.vecY();
		trussYVector = coord.vecZ();
	}

	if ( bIsHanger && strLeftorRight == "RIGHT" )
	{
		trussXVector = -trussXVector;
	}

	trussXVector.normalize();
	trussYVector.normalize();
	trussZVector.normalize();
	
	trussXVector.vis(_Pt0);
	trussYVector.vis(_Pt0);
	trussZVector.vis(_Pt0);
	
	Display disp(-1);

	int nMetric = ( U(1,"mm") == 1.0 );

	double dWidth = _Map.getDouble("PlyWidth") * _Map.getInt("Plies");
	
	Point3d ptLeft( _Pt0 - trussYVector * ( dWidth / 2.0 )  );
	Point3d ptRight( _Pt0 + trussYVector * ( dWidth / 2.0 )  );

	// Now just plot a simple hanger...
	// Now just plot a simple hanger...
	if ( bIsHanger )
	{

		String strFixingName = _Map.getString( "FixingName" );
		strFixingName.trimLeft();
		strFixingName.trimRight();
	
		disp.textHeight( U(15) ); 
		disp.draw( strFixingName ,  _Pt0, trussXVector, trussZVector , 1 , -1.2 );
	
		String sModel[0];
		double dWidthH[0];
		double dHeightH[0];
		double dBackH[0];
		double dThickH[0];
		double dLegStart[0];
		double dLegLength[0];
		double dLegWidth[0];
		
		//SST IUB Model
		sModel.append("IUB190_75");		dWidthH.append(U(75));		dHeightH.append(U(202));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(202));	dLegWidth.append(U(38));
		sModel.append("IUB215_75");		dWidthH.append(U(75));		dHeightH.append(U(225));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(225));	dLegWidth.append(U(38));
		sModel.append("IUB249_75");		dWidthH.append(U(75));		dHeightH.append(U(254));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(254));	dLegWidth.append(U(38));
		sModel.append("IUB295_75");		dWidthH.append(U(75));		dHeightH.append(U(304));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(304));	dLegWidth.append(U(38));
		sModel.append("IUB375_75");		dWidthH.append(U(75));		dHeightH.append(U(373));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(373));	dLegWidth.append(U(38));
		sModel.append("IUB415_75");		dWidthH.append(U(75));		dHeightH.append(U(417));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(417));	dLegWidth.append(U(38));
		sModel.append("IUB419_75");		dWidthH.append(U(75));		dHeightH.append(U(421));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(421));	dLegWidth.append(U(38));
		
		sModel.append("IUB190_100");		dWidthH.append(U(100));		dHeightH.append(U(202));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(202));	dLegWidth.append(U(38));
		sModel.append("IUB215_100");		dWidthH.append(U(100));		dHeightH.append(U(225));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(225));	dLegWidth.append(U(38));
		sModel.append("IUB249_100");		dWidthH.append(U(100));		dHeightH.append(U(254));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(254));	dLegWidth.append(U(38));
		sModel.append("IUB295_100");		dWidthH.append(U(100));		dHeightH.append(U(304));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(304));	dLegWidth.append(U(38));
		sModel.append("IUB375_100");		dWidthH.append(U(100));		dHeightH.append(U(373));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(373));	dLegWidth.append(U(38));
		sModel.append("IUB415_100");		dWidthH.append(U(100));		dHeightH.append(U(417));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(417));	dLegWidth.append(U(38));
		sModel.append("IUB419_100");		dWidthH.append(U(100));		dHeightH.append(U(421));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(421));	dLegWidth.append(U(38));
				
		sModel.append("IUB190_125");		dWidthH.append(U(125));		dHeightH.append(U(202));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(202));	dLegWidth.append(U(38));
		sModel.append("IUB215_125");		dWidthH.append(U(125));		dHeightH.append(U(225));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(225));	dLegWidth.append(U(38));
		sModel.append("IUB249_125");		dWidthH.append(U(125));		dHeightH.append(U(254));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(254));	dLegWidth.append(U(38));
		sModel.append("IUB295_125");		dWidthH.append(U(125));		dHeightH.append(U(304));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(304));	dLegWidth.append(U(38));
		sModel.append("IUB375_125");		dWidthH.append(U(125));		dHeightH.append(U(373));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(373));	dLegWidth.append(U(38));
		sModel.append("IUB415_125");		dWidthH.append(U(125));		dHeightH.append(U(417));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(417));	dLegWidth.append(U(38));
		sModel.append("IUB419_125");		dWidthH.append(U(125));		dHeightH.append(U(421));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(421));	dLegWidth.append(U(38));

		sModel.append("IUB190_150");		dWidthH.append(U(150));		dHeightH.append(U(202));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(202));	dLegWidth.append(U(38));
		sModel.append("IUB215_150");		dWidthH.append(U(150));		dHeightH.append(U(225));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(225));	dLegWidth.append(U(38));
		sModel.append("IUB249_150");		dWidthH.append(U(150));		dHeightH.append(U(254));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(254));	dLegWidth.append(U(38));
		sModel.append("IUB295_150");		dWidthH.append(U(150));		dHeightH.append(U(304));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(304));	dLegWidth.append(U(38));
		sModel.append("IUB375_150");		dWidthH.append(U(150));		dHeightH.append(U(373));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(373));	dLegWidth.append(U(38));
		sModel.append("IUB415_150");		dWidthH.append(U(150));		dHeightH.append(U(417));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(417));	dLegWidth.append(U(38));
		sModel.append("IUB419_150");		dWidthH.append(U(150));		dHeightH.append(U(421));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(421));	dLegWidth.append(U(38));
		
		//Cullen KM Models
		sModel.append("KM38");		dWidthH.append(U(38));		dHeightH.append(U(52));		dBackH.append(U(50));	dThickH.append(U(0.9));	dLegStart.append(U(10));	dLegLength.append(U(52));	dLegWidth.append(U(35));
		sModel.append("KM44");		dWidthH.append(U(44));		dHeightH.append(U(49));		dBackH.append(U(50));	dThickH.append(U(0.9));	dLegStart.append(U(10));	dLegLength.append(U(49));	dLegWidth.append(U(35));
		sModel.append("KM50");		dWidthH.append(U(50));		dHeightH.append(U(46));		dBackH.append(U(50));	dThickH.append(U(0.9));	dLegStart.append(U(10));	dLegLength.append(U(46));	dLegWidth.append(U(35));

		sModel.append("DEFAULT");		dWidthH.append(U(dWidth));		dHeightH.append(U(75));		dBackH.append(U(50));	dThickH.append(U(1.2));	dLegStart.append(U(0));	dLegLength.append(U(50));	dLegWidth.append(U(35));
		
		int nIndex=sModel.find(strFixingName, -1);
		
		if (nIndex == -1)
		{
			nIndex = sModel.find("DEFAULT", -1);
		}
		
		if (nIndex!=-1)
		{
			Point3d ptLeftH= _Pt0 - trussYVector * ( dWidthH[nIndex] * .5 );
			Point3d ptRightH= _Pt0 + trussYVector * ( dWidthH[nIndex] * .5 );
			
			//Left Plate
			PLine plLeftPlate(-trussYVector);
			plLeftPlate.addVertex(ptLeftH);
			plLeftPlate.addVertex(ptLeftH+trussXVector*dBackH[nIndex]);
			plLeftPlate.addVertex(ptLeftH+trussXVector*dBackH[nIndex]+trussZVector*dHeightH[nIndex]);
			plLeftPlate.addVertex(ptLeftH+trussZVector*dHeightH[nIndex]);
			plLeftPlate.close();
			disp.draw(Body(plLeftPlate, -trussYVector*dThickH[nIndex], 1));
			
			//Right Plate
			PLine plRightPlate(trussYVector);
			plRightPlate.addVertex(ptRightH);
			plRightPlate.addVertex(ptRightH+trussXVector*dBackH[nIndex]);
			plRightPlate.addVertex(ptRightH+trussXVector*dBackH[nIndex]+trussZVector*dHeightH[nIndex]);
			plRightPlate.addVertex(ptRightH+trussZVector*dHeightH[nIndex]);
			plRightPlate.close();
			disp.draw(Body(plRightPlate, trussYVector*dThickH[nIndex], 1));
			
			//Bottom Plate
			PLine plBottomPlate(-trussZVector);
			plBottomPlate.addVertex(ptRightH+trussYVector*dThickH[nIndex]);
			plBottomPlate.addVertex(ptLeftH-trussYVector*dThickH[nIndex]);
			plBottomPlate.addVertex(ptLeftH+trussXVector*dBackH[nIndex]-trussYVector*dThickH[nIndex]);
			plBottomPlate.addVertex(ptRightH+trussXVector*dBackH[nIndex]+trussYVector*dThickH[nIndex]);
			plBottomPlate.close();
			disp.draw(Body(plBottomPlate, -trussZVector*dThickH[nIndex], 1));
			
			//Left Leg
			PLine plLeftLeg(trussXVector);
			plLeftLeg.addVertex(ptLeftH+trussZVector*dLegStart[nIndex]);
			plLeftLeg.addVertex(ptLeftH+trussZVector*dLegStart[nIndex]-trussYVector*dLegWidth[nIndex]);
			plLeftLeg.addVertex(ptLeftH-trussYVector*dLegWidth[nIndex]+trussZVector*dLegLength[nIndex]);
			plLeftLeg.addVertex(ptLeftH+trussZVector*dLegLength[nIndex]);
			plLeftLeg.close();
			disp.draw(Body(plLeftLeg, trussXVector*dThickH[nIndex], 1));
	
			//Right Leg
			PLine plRightLeg(trussXVector);
			plRightLeg.addVertex(ptRightH+trussZVector*dLegStart[nIndex]);
			plRightLeg.addVertex(ptRightH+trussZVector*dLegStart[nIndex]+trussYVector*dLegWidth[nIndex]);
			plRightLeg.addVertex(ptRightH+trussYVector*dLegWidth[nIndex]+trussZVector*dLegLength[nIndex]);
			plRightLeg.addVertex(ptRightH+trussZVector*dLegLength[nIndex]);
			plRightLeg.close();
			disp.draw(Body(plRightLeg, trussXVector*dThickH[nIndex], 1));
		}
		else //Display just 2 Plines if the hanger is not available
		{
			PLine lnSideLeft( ptLeft);
			lnSideLeft.addVertex( ptLeft + trussZVector * U( 50 ) );
			lnSideLeft.addVertex( ptLeft + trussXVector * U( 50 ) );
			lnSideLeft.addVertex( ptLeft );
			disp.draw( lnSideLeft );
		
			PLine lnSideRight( ptRight );
			lnSideRight.addVertex( ptRight + trussZVector * U( 50 ) );
			lnSideRight.addVertex( ptRight + trussXVector * U( 50 ) );
			lnSideRight.addVertex( ptRight );
			disp.draw( lnSideRight );
		}
	}






#End
#BeginThumbnail


















#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-20297: Corrected coordinate system of hanger." />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="3" />
      <str nm="Date" vl="01-Nov-23 2:41:43 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End