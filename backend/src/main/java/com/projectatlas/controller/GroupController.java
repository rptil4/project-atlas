package com.projectatlas.controller;

import com.projectatlas.entity.Group;
import com.projectatlas.service.GroupService;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/groups")
@CrossOrigin(origins = "*")
@Transactional
public class GroupController {

    private final GroupService groupService;

    public GroupController(GroupService groupService) {
        this.groupService = groupService;
    }

    // =========================================================
    // GET ALL GROUPS
    // =========================================================

    @GetMapping
    public List<GroupResponse> getGroups() {

        return groupService.getAllGroups()
                .stream()
                .map(this::toResponse)
                .toList();
    }

    // =========================================================
    // GET ONE GROUP
    // =========================================================

    @GetMapping("/{id}")
    public GroupResponse getGroup(
            @PathVariable Long id) {

        return toResponse(
                groupService.getGroup(id)
        );
    }

    // =========================================================
    // CREATE GROUP
    // =========================================================

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public GroupResponse createGroup(
            @RequestBody CreateGroupRequest request) {

        Group group =
                groupService.createGroup(
                        request.name(),
                        request.memberIds()
                );

        return toResponse(group);
    }

    // =========================================================
    // UPDATE GROUP
    // =========================================================

    @PutMapping("/{id}")
    public GroupResponse updateGroup(
            @PathVariable Long id,
            @RequestBody UpdateGroupRequest request) {

        return toResponse(
                groupService.updateGroup(
                        id,
                        request.name()
                )
        );
    }

    // =========================================================
    // DELETE GROUP
    // =========================================================

    @DeleteMapping("/{id}")
    public void deleteGroup(
            @PathVariable Long id) {

        groupService.deleteGroup(id);
    }

    // =========================================================
    // ADD MEMBER
    // =========================================================

    @PostMapping("/{id}/members/{personId}")
    public GroupResponse addMember(
            @PathVariable Long id,
            @PathVariable Long personId) {

        return toResponse(
                groupService.addMember(
                        id,
                        personId
                )
        );
    }

    // =========================================================
    // REMOVE MEMBER
    // =========================================================

    @DeleteMapping("/{id}/members/{personId}")
    public GroupResponse removeMember(
            @PathVariable Long id,
            @PathVariable Long personId) {

        return toResponse(
                groupService.removeMember(
                        id,
                        personId
                )
        );
    }

    // =========================================================
    // RESPONSE MAPPING
    // =========================================================

    private GroupResponse toResponse(Group group) {

        List<PersonResponse> members =
                group.getMembers()
                        .stream()
                        .map(person ->
                                new PersonResponse(
                                        person.getId(),
                                        person.getName()
                                )
                        )
                        .toList();

        return new GroupResponse(
                group.getId(),
                group.getName(),
                members,
                group.getCreatedAt()
        );
    }

    // =========================================================
    // REQUEST / RESPONSE RECORDS
    // =========================================================

    public record CreateGroupRequest(
            String name,
            List<Long> memberIds
    ) {
    }

    public record UpdateGroupRequest(
            String name
    ) {
    }

    public record PersonResponse(
            Long id,
            String name
    ) {
    }

    public record GroupResponse(
            Long id,
            String name,
            List<PersonResponse> members,
            java.time.LocalDateTime createdAt
    ) {
    }
}
