package com.ticketdesk.service;

import java.util.List;

import com.ticketdesk.modal.AssetAssigneeModal;
import com.ticketdesk.modal.AssetsModal;
import com.ticketdesk.modal.CreateAssetRequest;

public interface AssetService {

	List<AssetsModal>  getAssets();

	List<AssetsModal> getAssetsByEmail(String email);

	List<AssetsModal> getAllAssets(String status, String type);

	List<AssetAssigneeModal> getAssetAssignees();

	AssetsModal createAsset(CreateAssetRequest request);

	AssetsModal assignAsset(Integer assetId, Integer assignedToId, String changedByEmail);

}
