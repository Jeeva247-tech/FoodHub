package servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import dao.CartDAO;
import daoImpl.CartDAOImpl;
import dao.OrderDAO;
import daoImpl.OrderDAOImpl;
import model.Cart;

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

        try {

            // 2. Receive selected cart ID

            int cartId = Integer.parseInt(
                request.getParameter("cartId"));

            if (cartId <= 0) {

                response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid cart ID");

                return;
            }

            // 3. Verify cart ownership

            CartDAO cartDAO = new CartDAOImpl();

            Cart cart = cartDAO.getCartByIdAndUserId(
                cartId, userId);

            if (cart == null) {

                response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Invalid cart");

                return;
            }

            // Checkout URL for selected restaurant

            String checkoutUrl =
                request.getContextPath()
                + "/checkout?cartId=" + cartId;

            // 4. Receive checkout form details

            String fullName =
                request.getParameter("fullName");

            String phone =
                request.getParameter("phone");

            String address =
                request.getParameter("address");

            String city =
                request.getParameter("city");

            String pincode =
                request.getParameter("pincode");

            String paymentMethod =
                request.getParameter("paymentMethod");

            // 5. Check empty fields

            if (isEmpty(fullName) ||
                isEmpty(phone) ||
                isEmpty(address) ||
                isEmpty(city) ||
                isEmpty(pincode) ||
                isEmpty(paymentMethod)) {

                response.sendRedirect(
                    checkoutUrl + "&error=empty");

                return;
            }

            // Remove unnecessary spaces

            fullName = fullName.trim();
            phone = phone.trim();
            address = address.trim();
            city = city.trim();
            pincode = pincode.trim();
            paymentMethod = paymentMethod.trim();

            // 6. Validate name and address length

            if (fullName.length() > 100 ||
                address.length() > 150 ||
                city.length() > 50) {

                response.sendRedirect(
                    checkoutUrl + "&error=invalidDetails");

                return;
            }

            // 7. Validate mobile number

            if (!phone.matches("[6-9][0-9]{9}")) {

                response.sendRedirect(
                    checkoutUrl + "&error=invalidPhone");

                return;
            }

            // 8. Validate pincode

            if (!pincode.matches("[1-9][0-9]{5}")) {

                response.sendRedirect(
                    checkoutUrl + "&error=invalidPincode");

                return;
            }

            // 9. Validate payment method

            if (!"COD".equals(paymentMethod)) {

                response.sendRedirect(
                    checkoutUrl + "&error=invalidPayment");

                return;
            }

            // 10. Combine complete delivery address

            String deliveryAddress =
                address + ", " + city + " - " + pincode;

            // 11. Create OrderDAO object

            OrderDAO orderDAO = new OrderDAOImpl();

            // 12. Place order from selected restaurant cart

            List<Integer> orderIds = orderDAO.placeOrder(
                userId,
                cartId,
                fullName,
                phone,
                deliveryAddress,
                paymentMethod
            );

            // 13. Check order result

            if (orderIds != null && !orderIds.isEmpty()) {

                session.setAttribute(
                    "placedOrderIds", orderIds);

                response.sendRedirect(
                    request.getContextPath()
                    + "/orderSuccess.jsp");

            } else {

                response.sendRedirect(
                    checkoutUrl + "&error=orderFailed");
            }

        } catch (NumberFormatException e) {

            response.sendError(
                HttpServletResponse.SC_BAD_REQUEST,
                "Invalid cart ID");

        } catch (IllegalStateException e) {

            throw new ServletException(
                "Unable to place order", e);
        }
    }

    // Helper method to validate empty values

    private boolean isEmpty(String value) {

        return value == null || value.trim().isEmpty();
    }
}