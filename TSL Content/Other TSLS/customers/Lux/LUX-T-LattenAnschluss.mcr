#Version 7
#BeginDescription
Version 1.0   th@hsbCAD.de   13.08.2008
   - erzeugt einen T-Anschluﬂ mit Lattenausklinkung

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
// on insert
	if (_bOnInsert)
	{
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);	
		
		// select beams
		_Beam.append(getBeam(T("|Select first beam|")));
		_Beam.append(getBeam(T("|Select second beam|")));
		
		// select lath's
		PrEntity ssE(T("|Select lath's|"), Beam());
		Beam bm[0];
		if (ssE.go()) {
			bm= ssE.beamSet();
		}	
		for(int i=0;i<bm.length();i++)
		{
			if (bm[i].vecX().isParallelTo(_Beam[1].vecX()) && _Beam.find(bm[i])<0)
				_Beam.append(bm[i]);
			else
			{
				String sMsg = bm[i].posnum() + " LHB:" + bm[i].solidLength() + "x" + bm[i].dH() + "x" + bm[i].dW() + " " + bm[i].material();				
				reportMessage("\n" +  sMsg + " " + T("|removed from selection set|"));					
			}
		}
		return;
	}	
//end on insert________________________________________________________________________________

	if (_Beam.length()<2)
	{	
		reportNotice("\n" + scriptName() + " invalid");
		eraseInstance();
		return;
	}

// stretch bm0
	_Beam[0].addTool(Cut(_Pt0,_Z1),1);
	
// mill
	LineSeg ls[0];	
	for(int i=2;i<_Beam.length();i++)
		if (_Beam[i].vecX().isParallelTo(_Beam[1].vecX()))
		{
			Vector3d vzTool;
			vzTool = _Y1;
			if (vzTool.dotProduct(_Beam[i].ptCen()-_Beam[0].ptCen())<0)
				vzTool *=-1;
			
			double dL, dW, dH;
			dL = _Beam[i].solidLength();
			dW = .5*_Beam[i].dW();
			dH = _Beam[i].dD(vzTool);
			Point3d ptBc = _Beam[i].ptCen()-_Z1*dW-.5*vzTool*dH;
			dW+= _Z1.dotProduct(_Beam[1].ptCen()-_Beam[i].ptCen());
			dH+= _Beam[0].dD(vzTool);
			
			if(dL>0 && dW>0 && dH>0)
			{
				BeamCut bc(ptBc,_X1,_Z1,vzTool,dL,dW,dH, 0,1,1);
				_Beam[0].addTool(bc);
				// collect ls for tool display
				ls.append(_Beam[i].realBody().shadowProfile(Plane(_Pt0,_X1)).extentInDir(_Z1));
			}
		}

// visualization
	Display dp(3);
	dp.draw(ls);

			

#End
#BeginThumbnail


#End
