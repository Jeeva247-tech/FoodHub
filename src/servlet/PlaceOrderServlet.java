package servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.OrderDAO;
import daoImpl.OrderDAOImpl;

@WebServlet("/placeOrder")
public class PlaceOrderServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // 1. Check customer login

        HttpSession session = request.getSession(false);

        if (session == null ||
            session.getAttribute("userId") == null) {

            response.sendRedirect(
                request.getContextPath() + "/login.jsp");

            return;
        }

        int userId = (Integer) session.getAttribute("userId");

        // 2. Receive checkout form details

        String fullName = request.getParameter("fullName");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String city = request.getParameter("city");
        String pincode = request.getParameter("pincode");
        String paymentMethod =
            request.getParameter("paymentMethod");

        // 3. Check empty fields

        if (isEmpty(fullName) ||
            isEmpty(phone) ||
            isEmpty(address) ||
            isEmpty(city) ||
            isEmpty(pincode) ||
            isEmpty(paymentMethod)) {

            response.sendRedirect(
                request.getContextPath()
                + "/checkout?error=empty");

            return;
        }

        // Remove unnecessary spaces

        fullName = fullName.trim();
        phone = phone.trim();
        address = address.trim();
        city = city.trim();
        pincode = pincode.trim();

        // 4. Validate name and address length

        if (fullName.length() > 100 ||
            address.length() > 150 ||
            city.length() > 50) {

            response.sendRedirect(
                request.getContextPath()
                + "/checkout?error=invalidDetails");

            return;
        }

        // 5. Validate mobile number

        if (!phone.matches("[6-9][0-9]{9}")) {

            response.sendRedirect(
                request.getContextPath()
                + "/checkout?error=invalidPhone");

            return;
        }

        // 6. Validate pincode

        if (!pincode.matches("[1-9][0-9]{5}")) {

            response.sendRedirect(
                request.getContextPath()
                + "/checkout?error=invalidPincode");

            return;
        }

        // 7. Validate payment method

        if (!"COD".equals(paymentMethod)) {

            response.sendRedirect(
                request.getContextPath()
                + "/checkout?error=invalidPayment");

            return;
        }

        // 8. Combine complete delivery address

        String deliveryAddress =
            address + ", " + city + " - " + pincode;

        // 9. Create OrderDAO object

        OrderDAO orderDAO = new OrderDAOImpl();

        // 10. Place customer orders

        List<Integer> orderIds = orderDAO.placeOrder(
            userId,
            fullName,
            phone,
            deliveryAddress,
            paymentMethod
        );

        // 11. Check order result

        if (orderIds != null && !orderIds.isEmpty()) {

            session.setAttribute(
                "placedOrderIds", orderIds);

            System.out.println(
                "Order placed successfully!");

            System.out.println(
                "Order IDs: " + orderIds);

            response.sendRedirect(
                request.getContextPath()
                + "/orderSuccess.jsp");

        } else {

            System.out.println("Order placement failed!");

            response.sendRedirect(
                request.getContextPath()
                + "/checkout?error=orderFailed");
        }
    }

    // Helper method to validate empty values

    private boolean isEmpty(String value) {

        return value == null || value.trim().isEmpty();
    }
}