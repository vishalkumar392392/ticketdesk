package com.ticketdesk.service;

import java.util.List;

import com.ticketdesk.entites.UserEntity;
import com.ticketdesk.exception.BadUserRequestException;
import com.ticketdesk.modal.ChangePasswordRequest;
import com.ticketdesk.modal.PageResponse;
import com.ticketdesk.modal.RegisterRequest;
import com.ticketdesk.modal.UpdateProfileRequest;
import com.ticketdesk.modal.UserModel;
import com.ticketdesk.modal.UpdateUserRequest;

public interface UserService {

	public UserEntity save(RegisterRequest request) throws BadUserRequestException;

	public List<UserModel> getAllUsers();

	public UserModel getByUserId(Integer id);

	public UserModel getByUserEmail(String email);

	UserModel updateUser(Integer id, UpdateUserRequest request);

	UserModel updateCurrentUserProfile(String email, UpdateProfileRequest request);

	void changeCurrentUserPassword(String email, ChangePasswordRequest request);

	PageResponse<UserModel>  getAllUsers(int page, int size, String role, String sort, String direction

	);

}
