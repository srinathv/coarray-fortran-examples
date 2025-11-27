program simple_coarray_edge_case
    ! Simpler edge cases that should compile with gfortran
    implicit none
    
    integer :: me, np, source, target, i
    integer, allocatable :: local_data(:)
    integer, codimension[*] :: flag, counter
    real, codimension[*] :: shared_value(10)  ! Non-allocatable for remote access
    
    ! Get image index and total number of images
    me = this_image()
    np = num_images()
    
    ! Edge case 1: Asymmetric local allocation
    ! Only odd images allocate local arrays
    if (mod(me, 2) == 1) then
        allocate(local_data(me * 10))
        local_data(:) = me * 100
        print '(A,I0,A,I0)', 'Image ', me, ' allocated ', me * 10, ' local elements'
    else
        allocate(local_data(0))
        print '(A,I0,A)', 'Image ', me, ' allocated ZERO local elements'
    end if
    
    ! Initialize coarray data
    flag = 0
    counter = me
    shared_value(:) = real(me) * 10.0
    
    sync all
    
    ! Edge case 2: Circular communication pattern
    source = mod(me, np) + 1
    target = merge(np, me - 1, me == 1)
    
    print '(A,I0,A,I0,A,I0)', 'Image ', me, ' will read from ', source, \
                              ' and write to ', target
    
    ! Edge case 3: Critical section for thread-safe operation
    critical
        if (allocated(local_data) .and. size(local_data) > 0) then
            local_data(1) = local_data(1) + me
        end if
        shared_value(1) = shared_value(1) + real(me)
    end critical
    
    sync all
    
    ! Edge case 4: Remote coarray access (reading from neighbor)
    ! This demonstrates accessing data from another image
    if (me > 1) then
        ! Access previous image's shared_value - need temp variable
        flag = int(shared_value(1)[me-1])
        print '(A,I0,A,F6.1)', 'Image ', me, ' read from previous: ', \
                                shared_value(1)[me-1]
    else
        ! Image 1 reads from last image (circular)
        flag = int(shared_value(1)[np])
        print '(A,I0,A,F6.1)', 'Image ', me, ' read from last image: ', \
                                shared_value(1)[np]
    end if
    
    sync all
    
    ! Edge case 5: Co_sum on shared value (all images participate)
    call co_sum(shared_value(1))
    
    if (me == 1) then
        print '(A,F8.1)', 'Co_sum result on image 1: ', shared_value(1)
    end if
    
    ! Edge case 6: Co_max on counter
    call co_max(counter)
    
    if (me == 1) then
        print *, ''
        print *, 'Test completed successfully!'
        print '(A,I0)', 'Total images: ', np
        print '(A,I0)', 'Max counter: ', counter
    end if
    
    ! Clean up
    if (allocated(local_data)) deallocate(local_data)
    
end program simple_coarray_edge_case
