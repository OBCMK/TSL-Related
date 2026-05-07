#Version 7
#BeginDescription
Version 1.0   29.09.2006   th@hsbCAD.de
DE
   - verschiebt alle gewählten Objekte von der XY-Ebene in die XZ-Ebene und dreht um einen
     freien Winkel der Z-Achse
   - das Verschiebemaß in Z kann über den Dialog eingegeben werden

EN
   - moves and rotates selected objects from XY-plane to XZ-Plane
   - an offset relativ to the absolut Z-Elevation can be defined
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	PropDouble dHeight(0, 0, T("Absolute base height"));
	
// bOnInsert
	if(_bOnInsert)
	{
		showDialog();
		// select entities to be rotated
		PrEntity ssE("\n" + T("Select a set of entities"),Entity());
  		if (ssE.go()) 
		    _Entity = ssE.set(); 

		_Pt0 = getPoint(T("select base point"));	
		String sMsg = T("select target point");
		Point3d ptLast = _Pt0;
		while (1) {		
			PrPoint ssP("\n" +  + " " + sMsg,ptLast); 
			if (ssP.go()==_kOk) // do the actual query
			{
				_PtG.append(ssP.value()); // retrieve the selected point
				sMsg = T("Next point") + " " + T("(Defines Direction)");
				ptLast = _PtG[_PtG.length()-1];
				if (_PtG.length() == 2)
					break;
			}
			else
				break;	
		}
		
		if (_PtG.length() == 2)
		{
			//relocate grips
			_PtG[0] = _PtG[0] - _ZW * (_ZW.dotProduct(_PtG[0]-_PtW) - dHeight);
			_PtG[1] = _PtG[1] - _ZW * (_ZW.dotProduct(_PtG[1]-_PtW) - dHeight);
			
			// set transformations
			CoordSys csTrans, csRot, csRot2;
			Vector3d vT = _PtG[0]-_Pt0;
			csTrans.setToTranslation(vT);
			Vector3d vx = _PtG[1]-_PtG[0];
			double dAngle = vx.angleTo(_XW);
			csRot.setToRotation(dAngle, _ZW, _PtG[0]);
			csRot2.setToRotation(90, vx, _PtG[0]);
			
			// transform all entities
			for (int i = 0; i < _Entity.length(); i++)
			{
				_Entity[i].transformBy(csTrans);
				_Entity[i].transformBy(csRot);					
				_Entity[i].transformBy(csRot2);	
			}
		}
		eraseInstance();
		return;
	}	
	


#End
#BeginThumbnail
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
'`4`%`'__V0``
`

#End
