#Version 8
#BeginDescription
HSB-Mark-Beams places marks on places where two beams are touching each other. Head-to-head contacts are nog considerd.
Side marking with lines only

Version 1.2   20.05.2008   th@hsbCAD.de
   - for headers the text will be written on top face (with jacks)  or bottom face (without jacks) of header
Version 1.1   16.05.2008   th@hsbCAD.de
   - new properties for text alignment















#End
#Type O
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//Basics and props
	Unit(1,"mm");

	String sYN[] = {T("|Yes|"), T("|No|")};
	PropString psLength (1,sYN,T("|Show beam Length|"));
	PropString psElement (2,sYN,T("|Show element name|"));
	PropString psNumber (3,sYN,T("|Show beam number|"));
	PropString psText (4,sYN,T("|Show connection text|"));
	PropInt piMinBeamLength(1,200,T("|Don't mark beams <|"));

	String sArTextPosition[] = {T("|Bottom|"), T("|Center|"), T("|Top|")};
	PropString sTextPosition(0, sArTextPosition, T("|Text Position|"),1);
	String sArTextAlignment[] = {T("|Left|"), T("|Center|"), T("|Right|")};
	PropString sTextAlignment(5, sArTextAlignment, T("|Text Alignment|"),2);
	PropInt nDirection(0, 0, T("|Hundegger Alignment|"));
	//PropInt piDirection(6,1,T("Hundegger direction"));
	int piDirection=1;
	
	String arHSBid[0];
	String arMinimiser[0];
	String arSubLabel[0];
	arHSBid.append("114");		arMinimiser.append("S");	arSubLabel.append("S");
	arHSBid.append("114");		arMinimiser.append("S");	arSubLabel.append("");
	arHSBid.append("117");		arMinimiser.append("S");	arSubLabel.append("");
	arHSBid.append("10002");	arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("10003");	arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("102");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("105");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("128");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("130");		arMinimiser.append("J");	arSubLabel.append("");
	arHSBid.append("131");		arMinimiser.append("K");	arSubLabel.append("");
	arHSBid.append("133");		arMinimiser.append("K");	arSubLabel.append("");
	arHSBid.append("138");		arMinimiser.append("K");	arSubLabel.append("");
	arHSBid.append("139");		arMinimiser.append("K");	arSubLabel.append("");
	arHSBid.append("81");		arMinimiser.append("K");	arSubLabel.append("");
	arHSBid.append("82");		arMinimiser.append("K");	arSubLabel.append("");
	arHSBid.append("79");		arMinimiser.append("J");	arSubLabel.append("");
	arHSBid.append("80");		arMinimiser.append("J");	arSubLabel.append("");
	arHSBid.append("88");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("89");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("90");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("95");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("96");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("97");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("98");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("99");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("84");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("85");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("214");		arMinimiser.append("K");	arSubLabel.append("");
	arHSBid.append("18");		arMinimiser.append("S");	arSubLabel.append("");
	arHSBid.append("24");		arMinimiser.append("S");	arSubLabel.append("");
	arHSBid.append("25");		arMinimiser.append("S");	arSubLabel.append("");
	arHSBid.append("30");		arMinimiser.append("S");	arSubLabel.append("");
	arHSBid.append("31");		arMinimiser.append("S");	arSubLabel.append("");
	arHSBid.append("78000");	arMinimiser.append("SS");	arSubLabel.append("");
	arHSBid.append("26");		arMinimiser.append("K");	arSubLabel.append("");
	arHSBid.append("73");		arMinimiser.append("J");	arSubLabel.append("");
	arHSBid.append("74");		arMinimiser.append("J");	arSubLabel.append("");
	arHSBid.append("66");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("67");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("68");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("69");		arMinimiser.append("C");	arSubLabel.append("");
	arHSBid.append("75");		arMinimiser.append("K");	arSubLabel.append("");
	arHSBid.append("76");		arMinimiser.append("K");	arSubLabel.append("");


// on insert
	if( _bOnInsert )
	{
		if( insertCycleCount()>1 ){eraseInstance(); return;}
		PrEntity ssE(T("\nSelect a set of elements"),Element());
		if(ssE.go()){
			_Element.append(ssE.elementSet());
		}
		showDialogOnce(T("_Default"));
		return;
	}//oninsert


// validate
	if( _Element.length()==0 )
		{eraseInstance();return;}

// int
	int nTextPosition = sArTextPosition.find(sTextPosition) - 1;
	int nTextAlignment = sArTextAlignment.find(sTextAlignment) - 1;
	
	
// do for each element
	for( int e=0;e<_Element.length();e++ )
	{
		Element el = _Element[e];

		//add for textprinting
		String sEleName= el.number();
		Vector3d vecNormalFacePrint = el.vecZ();
		Vector3d vecPerpRead = el.vecY();
	
		//Create coordsys.
		CoordSys csEl = el.coordSys();
	
		//Get all beams from this element.
		Beam arBm[] = el.beam();
	
		//On debug only	Display all beams of the element.
		if(_bOnDebug)
		{
		  Display dp(32);
		  for(int i=0; i<arBm.length(); i++)
		    dp.draw(arBm[i].realBody());
		}
	
		//Loop over all beams.
		for(int i=0; i<arBm.length(); i++)
		{
			String sBmLength(arBm[i].dL());
			String sBmNumber(arBm[i].posnum());
			String sPrintString();
			if (piMinBeamLength<arBm[i].dL())
			{
				if (psLength==T("|Yes|"))
					sPrintString=sBmLength+" ";
				if (psElement ==T("|Yes|"))
					sPrintString=sPrintString+sEleName+ " ";
				if (psNumber ==T("|Yes|"))
						sPrintString=sPrintString+sBmNumber;
			}
			//String sPrintString(sBmLength+" "+sEleName+" "+sBmNumber);
			//reportNotice("\n"+sPrintString);
			

			
			//print text on all beams
			// org one ->  Point3d ptOutside = arBm[i].ptCen()-(0.5*arBm[i].dL()+50)*arBm[i].vecX();
			Point3d ptOutside = arBm[i].ptCen()-arBm[i].vecX();
			
			// special alignment for headers TH 20.05.2008
			if (arBm[i].type() == 18)
			{
				// check if the header has a jacks
				int bHasJack;
				Beam bmJack[0];
				bmJack = arBm[i].filterBeamsTConnection(arBm, U(1),true );
				for (int j=0;j<bmJack.length();j++)
					if (bmJack[j].type() == 58)// jack over opening
					{
						bHasJack=true;
						break;	
					}
				if (bHasJack)
					vecNormalFacePrint	= -csEl.vecY();
				else
					vecNormalFacePrint	= csEl.vecY();					
				vecNormalFacePrint.vis(ptOutside,i);	
				
			}	
			Mark mk (ptOutside,vecNormalFacePrint , sPrintString);
	
			//Cut mk (ptOutside, _Beam0.vecX());
			//mk.setJapaneseMarking(TRUE);
			int iDirText = 0;
			if (arBm[i].vecX().crossProduct(vecNormalFacePrint ).dotProduct(vecPerpRead ) > 0)
				iDirText = 1;
			//mk.setTextPosition(_kCenter,_kCenter,iDirText);
			mk.setTextPosition(nTextPosition,nTextAlignment,nDirection);// TH 16.05.2008
			mk.suppressLine();
			
			arBm[i].addTool(mk);
	
			//	String strSubLabel = "";
			//	String strHSBid = arBm[i].hsbId();
			//	int foundID = arHSBid.find(strHSBid );
			//	if (foundID>-1){
				//	strSubLabel=arSubLabel[foundID];
			//	}
			
			//	arBm[i].setSubLabel(strSubLabel);
	
			//Define points on both sides of the beam
			Point3d ptBm1 = arBm[i].ptCen() - 0.5 * arBm[i].vecY() * arBm[i].dW();
			Point3d ptBm2 = arBm[i].ptCen() + 0.5 * arBm[i].vecY() * arBm[i].dW();
			//Define a line through those points in the vecX direction of this beam.
			Line lnBm1(ptBm1, arBm[i].vecX());
			Line lnBm2(ptBm2, arBm[i].vecX());
			//Filter all beams with a T-connection on this beam. dRange is 0.
			Beam arBmT[] = arBm[i].filterBeamsTConnection(arBm, 0.5 * arBm[i].dW(), TRUE);
	
			//get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
			String sCutAngle =arBm[i].strCutP() + ">";
			//filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
			String sAngle = sCutAngle.token(0,">");
			//Convert angle to double
			double dAngle = sAngle.atof();
			sAngle = abs(dAngle);
	
			if(abs(dAngle)>.001)
			{
				Point3d ptMark= arBm[i].ptCen()+(0.5*arBm[i].dL())*arBm[i].vecX();
				Vector3d vecNormalFace = arBm[i].vecY();
				if (dAngle>0)
					sAngle = "/"+sAngle;
				else
					sAngle = "\\"+sAngle;
	
				Mark mark1( ptMark, vecNormalFace,sAngle );
				int iDirText = 0;
				if (arBm[i].vecX().crossProduct(vecNormalFacePrint ).dotProduct(vecPerpRead ) > 0) 
					iDirText = 1;
				//mark1.setTextPosition(0,-1,iDirText);
				mark1.setTextPosition(nTextPosition,nTextAlignment,nDirection);// TH 16.05.2008
				arBm[i].addTool(mark1);
			}
	
	
			//get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
			String sCutAngleN =arBm[i].strCutN() + ">";
			//filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
			String sAngleN = sCutAngleN.token(0,">");
			//Convert angle to double
			double dAngleN = sAngleN.atof();
			sAngleN = abs(dAngleN);
			if(abs(dAngleN)>.001)
			{
				Point3d ptMark= arBm[i].ptCen()+(-0.5*arBm[i].dL())*arBm[i].vecX();
			  	Vector3d vecNormalFace = arBm[i].vecY();
		
				if (dAngleN>0)
					sAngleN = "\\"+sAngleN;
				else
					sAngleN = "/"+sAngleN;
		    	Mark mark1( ptMark, vecNormalFace,sAngleN );
				//	mark1.setTextPosition(0,1,0);
				int iDirText = 0;
				if (arBm[i].vecX().crossProduct(vecNormalFacePrint ).dotProduct(vecPerpRead ) > 0) 
					iDirText = 1;
				//mark1.setTextPosition(0,-1,iDirText);
				mark1.setTextPosition(nTextPosition,nTextAlignment,nDirection);// TH 16.05.2008
		    	arBm[i].addTool(mark1);
			}
		
			//Loop over all beams with a T-connection with male beam.
			for(int j=0; j<arBmT.length(); j++)
			{
				//Eliminate head-to-head beams.
		    	if( arBmT[j].hasTConnection(arBm[i], 0.5 * arBm[i].dW(), TRUE) ) 
					continue;
		
			    //Vector in direction of centerpoint of male beam
			    Vector3d vecNormalFace = arBmT[j].vecY();
			    if( arBmT[j].vecY().dotProduct(arBm[i].ptCen() - arBmT[j].ptCen()) < 0 )
			    	vecNormalFace = -arBmT[j].vecY();
		
		    	//Point for plane to find intersection with lines.
		    	Point3d ptMarkPlane = arBmT[j].ptCen() + 0.5 * vecNormalFace * arBmT[j].dW();
		
			    //Define points on beam with a T-connection
			    //Find intersection points with lines and a plane
			    if (abs(lnBm1.vecX().dotProduct(arBmT[j].vecY()))<0.01) continue;
			    if (abs(lnBm2.vecX().dotProduct(arBmT[j].vecY()))<0.01) continue;
			    Point3d ptMark1 = lnBm1.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);
			    Point3d ptMark2 = lnBm2.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);
			    ptMark1.vis();
			    ptMark2.vis();
			    //Define a Mark-tool which draws two lines on the female beam of the T-connection.
		
				String strMark = arBm[i].hsbId();
				int foundID = arHSBid.find(strMark);
				if (foundID>-1)
					strMark=arMinimiser[foundID];
		
				//Vector3d vecNormalFacePrint = arBmT[j].vecZ();
		
		
				int checkmark=ptMark1.X();
				if (psText ==T("|Yes|"))
				{
					Mark mark( ptMark1,ptMark2, vecNormalFacePrint,strMark);
					int iDirText = 0;
					if (arBmT[j].vecX().crossProduct(vecNormalFacePrint ).dotProduct(vecPerpRead ) > 0) 
						iDirText = 1;
					//mark.setTextPosition(0,-1,iDirText);
					mark.setTextPosition(nTextPosition,nTextAlignment,nDirection);// TH 16.05.2008
					arBmT[j].addTool(mark);
				}
				else
				{
					Mark mark( ptMark1,ptMark2, vecNormalFacePrint);
					int iDirText = 0;
					if (arBmT[j].vecX().crossProduct(vecNormalFacePrint ).dotProduct(vecPerpRead ) > 0)
						iDirText = 1;
					//mark.setTextPosition(0,-1,iDirText);
					mark.setTextPosition(nTextPosition,nTextAlignment,nDirection);// TH 16.05.2008
					arBmT[j].addTool(mark);
				}	   
			    //Add tool to the female beam of the T-connection.		
				//}else
			}
		}
	}

if( _bOnElementRecalc){
	eraseInstance();
}














#End
#BeginThumbnail











#End
